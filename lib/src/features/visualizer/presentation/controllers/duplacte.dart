import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/audio/fft/fft_service.dart';
import '../../../../core/audio/wav/wav_decoder.dart';
import '../../../../core/utils/ring_buffer.dart';
import '../../../audio/data/mic_input.dart';
import '../../../audio/data/file_input.dart';
import '../../../audio/data/player_service.dart';

class VisualizerState {
  final List<double> time; // ventana time-domain
  final List<double> freqs; // magnitudes [0..1]
  final List<List<double>> spectrogram; // columnas históricas
  final int sampleRate;
  final bool playing;
  final bool micActive;
  final String? fileName;

  VisualizerState({
    required this.time,
    required this.freqs,
    required this.spectrogram,
    required this.sampleRate,
    required this.playing,
    required this.micActive,
    this.fileName,
  });

  VisualizerState copyWith({
    List<double>? time,
    List<double>? freqs,
    List<List<double>>? spectrogram,
    int? sampleRate,
    bool? playing,
    bool? micActive,
    String? fileName,
  }) => VisualizerState(
    time: time ?? this.time,
    freqs: freqs ?? this.freqs,
    spectrogram: spectrogram ?? this.spectrogram,
    sampleRate: sampleRate ?? this.sampleRate,
    playing: playing ?? this.playing,
    micActive: micActive ?? this.micActive,
    fileName: fileName ?? this.fileName,
  );

  static VisualizerState initial() => VisualizerState(
    time: List.filled(1024, 0),
    freqs: List.filled(512, 0),
    spectrogram: <List<double>>[],
    sampleRate: 22050,
    playing: false,
    micActive: false,
    fileName: null,
  );
}

final visualizerControllerProvider =
    StateNotifierProvider<VisualizerController, VisualizerState>(
      (ref) => VisualizerController(),
    );

class VisualizerController extends StateNotifier<VisualizerState> {
  VisualizerController() : super(VisualizerState.initial());

  final _mic = MicInput();
  final _picker = FileInput();
  final _player = PlayerService();
  final _fft = FftService(fftSize: 1024);
  final _rb = RingBuffer(4096);
  WavData? _lastDecodedWav;

  StreamSubscription<List<double>>? _micSub;
  StreamSubscription<Duration>? _posSub;

  Future<void> startMic() async {
    await stopAll();
    final stream = await _mic.start(sampleRate: state.sampleRate);
    state = state.copyWith(micActive: true, playing: true, fileName: null);
    _micSub = stream.listen((samples) {
      _rb.writeAll(samples);
      if (_rb.isFilled) _tickFromBuffer();
    });
  }

  Future<void> stopMic() async {
    await _mic.stop();
    await _micSub?.cancel();
    state = state.copyWith(micActive: false, playing: false);
  }

  Future<void> pickWavAndPlay() async {
    await stopAll();
    final picked = await _picker.pickWav();
    if (picked == null) return;

    if (picked.bytes != null && kIsWeb) {
      // Web: decodifica para análisis + reproduce con base64 URI
      _lastDecodedWav = WavDecoder.decode(picked.bytes!);
      await _player.setWavBytes(picked.bytes!);
    } else if (picked.path != null) {
      // macOS/iOS/Android/Windows: decodifica + reproduce por path
      final fileBytes = await File(picked.path!).readAsBytes();
      _lastDecodedWav = WavDecoder.decode(fileBytes);
      await _player.setWavFilePath(picked.path!);
    }

    // Solo activa chip, aún no play
    state = state.copyWith(
      playing: false,
      fileName: picked.name,
      micActive: false,
    );
  }

  Future<void> playPause() async {
    if (state.micActive) {
      // mic no soporta "pausa", se reinicia
      if (state.playing) {
        await stopMic();
      } else {
        await startMic();
      }
      return;
    }

    if (state.playing) {
      state = state.copyWith(playing: false);
      await _player.player.pause();
      await _posSub?.cancel();
    } else {
      // Poner estado a "reproduciendo"
      state = state.copyWith(playing: true);
      await _player.player.play();

      // 🔹 Tick inicial inmediato para evitar “pantalla quieta” hasta el primer evento
      tickAtCurrentPlayerPosition();

      // 🔹 Fuerza un stream de posiciones con alta frecuencia (macOS/iOS/desktop)
      await _posSub?.cancel();
      _posSub = _player.player
          .createPositionStream(
            minPeriod: const Duration(milliseconds: 16), // ~60 FPS
            maxPeriod: const Duration(
              milliseconds: 40,
            ), // respaldo si hay carga
            steps: 1,
          )
          .listen((pos) {
            print('[pos] ${pos.inMilliseconds}');
            final wav = _lastDecodedWav;
            if (wav == null) return;

            int frame = (pos.inMilliseconds * wav.sampleRate ~/ 1000);
            final total = wav.samples.length;

            // Asegura índices válidos
            if (total < 1024) return;
            if (frame < 0) frame = 0;
            if (frame + 1024 > total) frame = total - 1024;

            final win = wav.samples.sublist(frame, frame + 1024);
            _rb.writeAll(win);
            _tickFrom(win);
          });
    }
  }

  void tickAtCurrentPlayerPosition() {
    final wav = _lastDecodedWav;
    if (wav == null) return;

    final pos = _player.player.position; // posición actual del player
    int frame = (pos.inMilliseconds * wav.sampleRate ~/ 1000);
    final total = wav.samples.length;

    if (total < 1024) return;
    if (frame < 0) frame = 0;
    if (frame + 1024 > total) frame = total - 1024;

    final win = wav.samples.sublist(frame, frame + 1024);
    _rb.writeAll(win);
    _tickFrom(win);
  }

  Future<void> stopAll() async {
    await _micSub?.cancel();
    await _posSub?.cancel();
    await _mic.stop();
    await _player.stop();
    _lastDecodedWav = null;
    state = VisualizerState.initial();
  }

  void _tickFromBuffer() => _tickFrom(_rb.lastWindow(1024));

  void _tickFrom(List<double> win) {
    print(
      '[tick] time=${win.length} freqs=${state.freqs.isEmpty ? 0 : state.freqs[0].toStringAsFixed(3)}',
    );
    final freq = _fft.magnitudes(win);
    final hist = List<List<double>>.from(state.spectrogram);
    hist.add(freq);
    const maxCols = 240;
    if (hist.length > maxCols) hist.removeAt(0);
    state = state.copyWith(time: win, freqs: freq, spectrogram: hist);
  }

  // --- Helper: empaqueta PCM16 mono a WAV mínimo (44 bytes) ---
  // Uint8List _wrapPcm16ToWav(Uint8List pcm, int sampleRate) {
  //   final dataLen = pcm.length;
  //   final byteRate = sampleRate * 2;
  //   final buffer = BytesBuilder();
  //   //void w8(int v) => buffer.add([v & 0xFF]);
  //   void w16(int v) {
  //     buffer.add([v & 0xFF, (v >> 8) & 0xFF]);
  //   }

  //   void w32(int v) {
  //     buffer.add([
  //       v & 0xFF,
  //       (v >> 8) & 0xFF,
  //       (v >> 16) & 0xFF,
  //       (v >> 24) & 0xFF,
  //     ]);
  //   }

  //   // RIFF header
  //   buffer.add('RIFF'.codeUnits);
  //   w32(36 + dataLen);
  //   buffer.add('WAVE'.codeUnits);
  //   // fmt chunk
  //   buffer.add('fmt '.codeUnits);
  //   w32(16); // PCM header size
  //   w16(1); // PCM
  //   w16(1); // mono
  //   w32(sampleRate);
  //   w32(byteRate);
  //   w16(2); // block align
  //   w16(16); // bits per sample
  //   // data
  //   buffer.add('data'.codeUnits);
  //   w32(dataLen);
  //   buffer.add(pcm);
  //   return buffer.toBytes();
  // }
}

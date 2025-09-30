import 'dart:typed_data';
import 'package:record/record.dart';

class MicInput {
  final _rec = AudioRecorder();

  Future<Stream<List<double>>> start({int sampleRate = 22050}) async {
    if (!await _rec.hasPermission()) {
      throw Exception('Sin permiso de micrófono');
    }
    final stream = await _rec.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
    );

    return stream.map((Uint8List chunk) {
      // Copia a buffer alineado para evitar RangeError en macOS/web
      final aligned = Uint8List.fromList(chunk);
      final i16 = Int16List.view(aligned.buffer);
      return List<double>.generate(i16.length, (i) => i16[i] / 32768.0);
    });
  }

  Future<void> stop() => _rec.stop();
  void dispose() => _rec.dispose();
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class PlayerService {
  final player = AudioPlayer();

  Future<void> setWavFilePath(String path) async {
    await player.setFilePath(path);
  }

  Future<void> setWavBytes(Uint8List bytes) async {
    if (kIsWeb) {
      // En Web: genera un data URI válido
      final base64 = base64Encode(bytes);
      final uri = 'data:audio/wav;base64,$base64';
      await player.setUrl(uri);
    } else {
      // En plataformas nativas NO usar bytes → usar setFilePath
      throw UnsupportedError('setWavBytes solo está soportado en Web');
    }
  }

  Stream<Duration> get positionStream => player.positionStream;
  Future<void> play() => player.play();
  Future<void> pause() => player.pause();
  Future<void> stop() => player.stop();
  Future<void> dispose() => player.dispose();
}

/// Fuente simple para bytes en memoria.
class MyBytesSource extends StreamAudioSource {
  final Uint8List bytes;
  final String contentType;
  MyBytesSource(this.bytes, {required this.contentType});

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(bytes.sublist(start, end)),
      contentType: contentType,
    );
  }
}

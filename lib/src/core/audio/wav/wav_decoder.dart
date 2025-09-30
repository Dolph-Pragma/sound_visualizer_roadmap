import 'dart:typed_data';

class WavData {
  final int sampleRate;
  final int channels;
  final List<double> samples; // mono normalizado [-1,1]
  WavData(this.sampleRate, this.channels, this.samples);
}

class WavDecoder {
  static WavData decode(Uint8List bytes) {
    final bd = ByteData.sublistView(bytes);
    // Cabeceras mínimas
    if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
        String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
      throw FormatException('No es WAV PCM');
    }
    int offset = 12;
    int sampleRate = 44100;
    int channels = 1;
    int bitsPerSample = 16;
    int dataOffset = -1;
    int dataSize = 0;

    while (offset + 8 <= bytes.length) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final chunkSize = bd.getUint32(offset + 4, Endian.little);
      offset += 8;
      if (chunkId == 'fmt ') {
        final audioFormat = bd.getUint16(offset, Endian.little);
        channels = bd.getUint16(offset + 2, Endian.little);
        sampleRate = bd.getUint32(offset + 4, Endian.little);
        bitsPerSample = bd.getUint16(offset + 14, Endian.little);
        if (audioFormat != 1 && audioFormat != 3) {
          // 1 PCM, 3 Float32
          throw FormatException('Formato WAV no soportado (solo PCM/Float32)');
        }
      } else if (chunkId == 'data') {
        dataOffset = offset;
        dataSize = chunkSize;
      }
      offset += chunkSize;
    }
    if (dataOffset < 0) throw FormatException('Chunk data no encontrado');

    final data = bytes.sublist(dataOffset, dataOffset + dataSize);
    final totalFrames = (data.length * 8) ~/ (channels * bitsPerSample);
    final out = List<double>.filled(totalFrames, 0.0);

    if (bitsPerSample == 16) {
      final i16 = Int16List.view(
        data.buffer,
        data.offsetInBytes,
        data.length ~/ 2,
      );
      for (int f = 0, idx = 0; f < totalFrames; f++) {
        double sum = 0;
        for (int ch = 0; ch < channels; ch++) {
          sum += i16[idx++] / 32768.0;
        }
        out[f] = sum / channels;
      }
    } else if (bitsPerSample == 32) {
      // Puede ser PCM32 o Float32 (audioFormat ya validado)
      final i32 = Float32List.view(
        data.buffer,
        data.offsetInBytes,
        data.length ~/ 4,
      );
      for (int f = 0, idx = 0; f < totalFrames; f++) {
        double sum = 0;
        for (int ch = 0; ch < channels; ch++) sum += i32[idx++];
        out[f] = (sum / channels).clamp(-1.0, 1.0);
      }
    } else {
      throw FormatException('bitsPerSample no soportado: $bitsPerSample');
    }

    return WavData(sampleRate, channels, out);
  }
}

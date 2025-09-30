import 'dart:math';

/// Ring buffer de double para audio.
class RingBuffer {
  final List<double> _buf;
  int _write = 0;
  bool _filled = false;

  RingBuffer(int capacity) : _buf = List.filled(capacity, 0.0);

  int get capacity => _buf.length;
  bool get isFilled => _filled;

  void writeAll(List<double> samples) {
    for (final s in samples) {
      _buf[_write] = s;
      _write = (_write + 1) % capacity;
      if (_write == 0) _filled = true;
    }
  }

  /// Lee una ventana de [size] terminada en el último write.
  List<double> lastWindow(int size) {
    final out = List<double>.filled(size, 0.0);
    final end = _write;
    final start = (end - size) % capacity;
    for (int i = 0; i < size; i++) {
      int idx = (start + i) % capacity;
      out[i] = _buf[idx];
    }
    return out;
  }

  /// RMS rápido (energía) sobre N muestras.
  double rms(int n) {
    final win = lastWindow(n);
    double sum = 0;
    for (final v in win) {
      sum += v * v;
    }
    return sqrt(sum / n);
  }
}

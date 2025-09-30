import 'dart:math';
import 'package:fftea/fftea.dart';

class FftService {
  final int fftSize;
  final FFT _fft;

  FftService({this.fftSize = 1024}) : _fft = FFT(fftSize);

  List<double> magnitudes(List<double> mono, {List<double>? prev}) {
    final freqs = _fft.realFft(mono);
    final mags = List<double>.filled(fftSize ~/ 2, 0.0);

    for (int k = 0; k < mags.length; k++) {
      final c = freqs[k];
      final re = c.x;
      final im = c.y;
      mags[k] = re * re + im * im;
    }

    // 🔹 Escala a dB
    for (int i = 0; i < mags.length; i++) {
      mags[i] = 20 * log(mags[i] + 1e-9);
      if (mags[i] < -50) mags[i] = -50; // Piso de ruido
    }

    // 🔹 Normalización fija (-50dB → 0, 0dB → 1)
    const minDb = -50.0;
    const maxDb = 0.0;
    for (int i = 0; i < mags.length; i++) {
      mags[i] = ((mags[i] - minDb) / (maxDb - minDb)).clamp(0, 1);
    }

    // 🔹 Suavizado opcional
    if (prev != null && prev.length == mags.length) {
      const alpha = 0.6;
      for (int i = 0; i < mags.length; i++) {
        mags[i] = alpha * mags[i] + (1 - alpha) * prev[i];
      }
    }

    return mags;
  }
}

/// Pequeño wrapper para evitar importar dart:math aquí.
double mathLog(double x) => (x <= 0) ? -1e9 : (x > 0 ? (x).log : 0);

extension _Log on double {
  double get log => (this == 0) ? -1e9 : (1.0 * (dartCoreLog(this)));
}

double dartCoreLog(double v) =>
    (v).toString() != "" ? (v > 0 ? (v).loge : -1e9) : -1e9;

extension _E on double {
  double get loge => (this == 0) ? -1e9 : (1.0 * (dartMathLog(this)));
}

double dartMathLog(double v) => (v <= 0) ? -1e9 : (v).toDouble().logBaseE();

extension _NativeLog on double {
  double logBaseE() => (this > 0) ? (1.0 * (log(this))) : -1e9;
}

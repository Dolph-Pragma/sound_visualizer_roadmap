import 'package:flutter/material.dart';
import '../../presentation/controllers/mode_provider.dart';
import '../painters/bars_painter.dart';
import '../painters/circular_painter.dart';
import '../painters/line_painter.dart';
import '../painters/spectrogram_painter.dart';
import '../painters/particles_painter.dart';
import '../painters/geometric_painter.dart';

class VisualizerCanvas extends StatelessWidget {
  final VisualMode mode;
  final List<double> time;
  final List<double> freqs;
  final List<List<double>> spectrogram;

  const VisualizerCanvas({
    super.key,
    required this.mode,
    required this.time,
    required this.freqs,
    required this.spectrogram,
  });

  @override
  Widget build(BuildContext context) {
    final painter = switch (mode) {
      VisualMode.bars => BarsPainter(freqs),
      VisualMode.circular => CircularSpectrumPainter(freqs),
      VisualMode.line => LineWavePainter(time),
      VisualMode.spectrogram => SpectrogramPainter(spectrogram),
      VisualMode.particles => ParticlesPainter(freqs),
      VisualMode.geometric => GeometricPainter(freqs),
    };

    return RepaintBoundary(
      child: CustomPaint(painter: painter, child: const SizedBox.expand()),
    );
  }
}

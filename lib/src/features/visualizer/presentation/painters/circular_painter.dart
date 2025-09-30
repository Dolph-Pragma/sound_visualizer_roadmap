import 'package:flutter/material.dart';
import 'dart:math';

class CircularSpectrumPainter extends CustomPainter {
  final List<double> f;
  CircularSpectrumPainter(this.f);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) / 2 * 0.3;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white12;
    canvas.drawCircle(center, radius, base);

    final n = 128;
    final step = (f.length / n).floor().clamp(1, f.length);
    final sweep = 2 * pi / n;

    for (int i = 0; i < n; i++) {
      double m = 0;
      for (int k = 0; k < step; k++) {
        m += f[(i * step + k).clamp(0, f.length - 1)];
      }
      m /= step;
      final len = m * radius * 0.9 + 4;
      final angle = i * sweep;
      final a = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );
      final b = Offset(
        center.dx + cos(angle) * (radius + len),
        center.dy + sin(angle) * (radius + len),
      );
      final p = Paint()
        ..strokeWidth = 3
        ..color =
            Color.lerp(const Color(0xFF00D1B2), const Color(0xFF7C4DFF), m) ??
            Colors.white;
      canvas.drawLine(a, b, p);
    }
  }

  @override
  bool shouldRepaint(covariant CircularSpectrumPainter old) =>
      !identical(old.f, f);
}

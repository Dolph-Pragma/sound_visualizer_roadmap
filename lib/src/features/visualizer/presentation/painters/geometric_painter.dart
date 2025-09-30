import 'package:flutter/material.dart';
import 'dart:math';

class GeometricPainter extends CustomPainter {
  final List<double> f;
  GeometricPainter(this.f);

  double _band(int a, int b) {
    double s = 0;
    int n = 0;
    for (int i = a; i < b && i < f.length; i++) {
      s += f[i];
      n++;
    }
    return n == 0 ? 0 : s / n;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final low = _band(0, 16);
    final mid = _band(16, 48);
    final hi = _band(48, 128);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0E1117),
    );

    // Círculo pulsante (low)
    final r = (min(size.width, size.height) * (0.15 + 0.25 * low))
        .clamp(20, 999)
        .toDouble();
    canvas.drawCircle(
      center,
      r,
      Paint()..color = const Color(0xFF00D1B2).withOpacity(0.3 + 0.5 * low),
    );

    // Cuadrado rotando (mid)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(mid * pi);
    final s = (min(size.width, size.height) * (0.2 + 0.25 * mid));
    final rect = Rect.fromCenter(center: Offset.zero, width: s, height: s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF7C4DFF).withOpacity(0.7),
    );
    canvas.restore();

    // Triángulo “latido” (hi)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-hi * pi * 1.2);
    final t = Path()
      ..moveTo(0, -s * 0.35)
      ..lineTo(-s * (0.25 + 0.2 * hi), s * 0.25)
      ..lineTo(s * (0.25 + 0.2 * hi), s * 0.25)
      ..close();
    canvas.drawPath(
      t,
      Paint()..color = Colors.white.withOpacity(0.25 + 0.5 * hi),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GeometricPainter old) => !identical(old.f, f);
}

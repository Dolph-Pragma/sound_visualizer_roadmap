import 'package:flutter/material.dart';

class BarsPainter extends CustomPainter {
  final List<double> f; // [0..1]
  BarsPainter(this.f);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0F1115);
    canvas.drawRect(Offset.zero & size, bg);

    final nBars = 64;
    final step = (f.length / nBars).floor().clamp(1, f.length);
    final barW = size.width / (nBars * 2); // 🔹 mitad porque dibujamos espejo
    final grad = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: const [Color(0xFF00D1B2), Color(0xFF7C4DFF)],
    );
    final rect = Offset.zero & size;
    final shader = grad.createShader(rect);

    final centerX = size.width / 2;

    for (int i = 0; i < nBars; i++) {
      double m = 0;
      final start = i * step;
      for (int k = 0; k < step; k++) {
        m += f[(start + k).clamp(0, f.length - 1)];
      }
      m /= step; // promedio
      final h = (m * size.height).clamp(2.0, size.height);

      final paint = Paint()..shader = shader;

      // 🔹 Barra derecha
      final rRight = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + i * barW, size.height - h, barW * 0.8, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(rRight, paint);

      // 🔹 Barra izquierda (espejo)
      final rLeft = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - (i + 1) * barW, size.height - h, barW * 0.8, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(rLeft, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BarsPainter old) => !identical(old.f, f);
}

import 'package:flutter/material.dart';

class LineWavePainter extends CustomPainter {
  final List<double> t; // time-domain
  LineWavePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0F1115);
    canvas.drawRect(Offset.zero & size, bg);

    final path = Path();
    final n = t.length;
    for (int i = 0; i < n; i++) {
      final x = i * (size.width / (n - 1));
      final y = size.height * 0.5 - t[i] * (size.height * 0.45);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = const LinearGradient(
        colors: [Color(0xFF7C4DFF), Color(0xFF00D1B2)],
      ).createShader(Offset.zero & size);

    // Suavizado rápido: blur + stroke
    final blur = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);

    canvas.drawPath(path, blur);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant LineWavePainter old) => !identical(old.t, t);
}

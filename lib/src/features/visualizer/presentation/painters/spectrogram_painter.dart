import 'package:flutter/material.dart';

class SpectrogramPainter extends CustomPainter {
  final List<List<double>> hist; // columnas de frecuencias [0..1]
  SpectrogramPainter(this.hist);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0B0D12);
    canvas.drawRect(Offset.zero & size, bg);

    if (hist.isEmpty) return;
    final cols = hist.length;
    final bins = hist.last.length;
    final colW = size.width / cols;
    final rowH = size.height / bins;

    // Gradiente “temperatura”
    Color map(double v) {
      if (v < 0.33) return Color.lerp(Colors.indigo, Colors.blue, v / 0.33)!;
      if (v < 0.66) {
        return Color.lerp(Colors.blue, Colors.greenAccent, (v - 0.33) / 0.33)!;
      }
      return Color.lerp(
        Colors.greenAccent,
        Colors.yellowAccent,
        (v - 0.66) / 0.34,
      )!;
    }

    for (int x = 0; x < cols; x++) {
      final col = hist[x];
      for (int y = 0; y < bins; y++) {
        final v = col[y].clamp(0.0, 1.0);
        final r = Rect.fromLTWH(
          x * colW,
          size.height - (y + 1) * rowH,
          colW + 1,
          rowH + 1,
        );
        final p = Paint()..color = map(v).withOpacity(v.clamp(0.1, 1.0));
        canvas.drawRect(r, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SpectrogramPainter old) =>
      !identical(old.hist, hist);
}

import 'package:flutter/material.dart';
import 'dart:math';

class ParticlesPainter extends CustomPainter {
  final List<double> f;
  static final _rng = Random();
  static final List<_Particle> _ps = [];

  ParticlesPainter(this.f) {
    // Emite según energía baja/alta
    final low = _band(0, 16);
    final hi = _band(48, 96);
    final count = (4 + (low + hi) * 24).toInt();
    for (int i = 0; i < count; i++) {
      _ps.add(
        _Particle(
          x: _rng.nextDouble(),
          y: 1.0,
          vx: (_rng.nextDouble() - 0.5) * 0.005,
          vy: -0.01 - _rng.nextDouble() * 0.02 * (0.2 + hi),
          life: 1.0,
          hue: _rng.nextDouble(),
        ),
      );
    }
    // Decadencia
    for (final p in _ps) {
      p.update();
    }
    _ps.removeWhere((p) => p.life <= 0);
  }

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
    final bg = Paint()..color = const Color(0xFF0A0C10);
    canvas.drawRect(Offset.zero & size, bg);

    for (final p in _ps) {
      final pos = Offset(p.x * size.width, p.y * size.height);
      final paint = Paint()
        ..color = HSVColor.fromAHSV(
          p.life.clamp(0, 1),
          200 + p.hue * 100,
          0.8,
          1,
        ).toColor()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(pos, 4 + (1 - p.life) * 8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlesPainter old) => true;
}

class _Particle {
  double x, y, vx, vy, life, hue;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.hue,
  });
  void update() {
    x += vx;
    y += vy;
    life -= 0.02;
    if (x < 0) x = 0;
    if (x > 1) x = 1;
  }
}

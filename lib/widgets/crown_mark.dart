import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Monogramme « couronne d'épines » — pure géométrie SVG-like via CustomPaint.
class CrownMark extends StatelessWidget {
  final double size;
  final Color color;
  final bool withLetter;

  const CrownMark({
    super.key,
    this.size = 100,
    this.color = MoneTokens.gold,
    this.withLetter = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CrownPainter(color: color, withLetter: withLetter),
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  final Color color;
  final bool withLetter;
  _CrownPainter({required this.color, required this.withLetter});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r1 = size.width * 0.32;
    final r2 = size.width * 0.42;

    // Halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [color.withOpacity(0.30), color.withOpacity(0.0)],
      ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.5));
    canvas.drawCircle(c, size.width * 0.46, halo);

    // Cercles guides
    final guide = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    canvas.drawCircle(c, r1, guide);
    canvas.drawCircle(c, r1 - 4, guide..color = color.withOpacity(0.3));

    // 14 épines
    final spine = Paint()
      ..color = color.withOpacity(0.85)
      ..strokeWidth = size.width * 0.014
      ..strokeCap = StrokeCap.round;
    const n = 14;
    for (var i = 0; i < n; i++) {
      final a = (i / n) * 2 * math.pi - math.pi / 2;
      final p1 = c + Offset(math.cos(a) * r1, math.sin(a) * r1);
      final p2 = c + Offset(math.cos(a) * r2, math.sin(a) * r2);
      canvas.drawLine(p1, p2, spine);
    }

    if (withLetter) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'M',
          style: MoneFonts.serif(
            size: size.width * 0.22,
            weight: FontWeight.w600,
            color: color,
            style: FontStyle.italic,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

import 'package:flutter/material.dart';
import '../theme.dart';

/// Pin sur la carte du Cameroun (coordonnées normalisées 0..100 / 0..150).
class CameroonPin {
  final String city;
  final String? label;
  final Color color;
  final double x;
  final double y;
  const CameroonPin({
    required this.city,
    required this.x,
    required this.y,
    this.label,
    this.color = MoneTokens.gold,
  });
}

/// Carte du Cameroun stylisée — contour SVG simplifié + villes + pins boutiques.
class CameroonMap extends StatelessWidget {
  final double height;
  final bool showLabels;
  final List<CameroonPin> pins;

  const CameroonMap({
    super.key,
    this.height = 300,
    this.showLabels = true,
    this.pins = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1842), Color(0xFF061030)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CameroonPainter(pins: pins, showLabels: showLabels),
            ),
          ),
          Positioned(
            top: 10, left: 12,
            child: Text('RÉPUBLIQUE DU CAMEROUN',
              style: MoneFonts.mono(size: 9, color: MoneTokens.gold, letterSpacing: 2)),
          ),
          Positioned(
            bottom: 10, right: 12,
            child: Text("7°22'N · 12°21'E\n475 442 km²",
              textAlign: TextAlign.right,
              style: MoneFonts.mono(size: 8, color: MoneTokens.steel.withOpacity(0.6), letterSpacing: 1.5)),
          ),
        ],
      ),
    );
  }
}

class _CameroonPainter extends CustomPainter {
  final List<CameroonPin> pins;
  final bool showLabels;
  _CameroonPainter({required this.pins, required this.showLabels});

  // Cameroun — outline simplifié sur viewBox 100×150 (lon→x, lat→y).
  static const _outline = <Offset>[
    Offset(50, 4), Offset(56, 8), Offset(60, 16), Offset(56, 24),
    Offset(60, 32), Offset(62, 42), Offset(58, 52), Offset(60, 60),
    Offset(66, 66), Offset(72, 74), Offset(78, 84), Offset(82, 94),
    Offset(86, 102), Offset(90, 112), Offset(88, 122), Offset(84, 130),
    Offset(78, 137), Offset(70, 141), Offset(60, 144), Offset(50, 146),
    Offset(42, 144), Offset(34, 146), Offset(28, 144), Offset(22, 138),
    Offset(18, 132), Offset(22, 124), Offset(20, 116), Offset(14, 112),
    Offset(10, 108), Offset(12, 100), Offset(16, 92),  Offset(14, 84),
    Offset(18, 76),  Offset(14, 68),  Offset(16, 60),  Offset(22, 54),
    Offset(26, 46),  Offset(28, 38),  Offset(26, 30),  Offset(30, 22),
    Offset(36, 16),  Offset(42, 10),
  ];

  // Villes principales (viewBox 100x150)
  static const _cities = <_City>[
    _City('Maroua', 56, 14),
    _City('Garoua', 56, 38),
    _City('Ngaoundéré', 58, 68),
    _City('Bamenda', 24, 90),
    _City('Bafoussam', 30, 102),
    _City('Bertoua', 72, 122),
    _City('Yaoundé', 50, 128),
    _City('Douala', 26, 130),
    _City('Limbé', 18, 122),
    _City('Kribi', 34, 140),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 100;
    final sy = size.height / 150;
    final scale = sx < sy ? sx : sy;
    // Center the map
    final offsetX = (size.width - 100 * scale) / 2;
    final offsetY = (size.height - 150 * scale) / 2;
    Offset p(Offset o) => Offset(offsetX + o.dx * scale, offsetY + o.dy * scale);
    Offset xy(double x, double y) => Offset(offsetX + x * scale, offsetY + y * scale);

    // Path country
    final path = Path()..moveTo(p(_outline.first).dx, p(_outline.first).dy);
    for (final o in _outline.skip(1)) {
      final q = p(o);
      path.lineTo(q.dx, q.dy);
    }
    path.close();

    // Shadow
    canvas.save();
    canvas.translate(0.8 * scale, 1.2 * scale);
    canvas.drawPath(path, Paint()..color = Colors.black.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5));
    canvas.restore();

    // Fill — stripes pattern via overlay
    canvas.drawPath(path, Paint()..shader = const LinearGradient(
      colors: [Color(0x2EC5A059), Color(0x1A3B69B9)],
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
    ).createShader(path.getBounds()));

    // Diagonal stripes inside the country
    canvas.save();
    canvas.clipPath(path);
    final stripe = Paint()
      ..color = MoneTokens.gold.withOpacity(0.18)
      ..strokeWidth = 0.4 * scale;
    for (double i = -150; i < 200; i += 3 * scale) {
      canvas.drawLine(Offset(i, 0), Offset(i + 200, 200), stripe);
    }
    canvas.restore();

    // Border gold
    canvas.drawPath(path, Paint()
      ..color = MoneTokens.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6 * scale
      ..strokeJoin = StrokeJoin.round);

    // Inner dashed (subtle)
    canvas.drawPath(path, Paint()
      ..color = MoneTokens.goldSoft.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.25 * scale);

    // Cities — pins or dots
    final pinMap = {for (final pin in pins) pin.city: pin};
    for (final city in _cities) {
      final pin = pinMap[city.name];
      final isStore = pin != null;
      final color = isStore ? pin.color : Colors.white.withOpacity(0.25);
      final pos = xy(city.x, city.y);

      if (isStore) {
        canvas.drawCircle(pos, 3.6 * scale, Paint()..color = color.withOpacity(0.18));
        canvas.drawCircle(pos, 2.2 * scale, Paint()..color = color.withOpacity(0.35));
        canvas.drawCircle(pos, 1.2 * scale, Paint()..color = color);
        canvas.drawCircle(pos, 1.2 * scale, Paint()
          ..color = const Color(0xFF1A1305)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.2 * scale);
      } else {
        canvas.drawCircle(pos, 0.6 * scale, Paint()..color = Colors.white.withOpacity(0.4));
      }

      if (showLabels) {
        final tp = TextPainter(
          text: TextSpan(
            text: city.name,
            style: MoneFonts.mono(
              size: 2.3 * scale,
              weight: isStore ? FontWeight.w600 : FontWeight.w400,
              color: isStore ? color : Colors.white.withOpacity(0.45),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, pos + Offset(2 * scale, -tp.height / 2));
      }
    }

    // Étoile capitale Yaoundé
    final yaounde = xy(48, 124);
    final tpStar = TextPainter(
      text: TextSpan(
        text: '★',
        style: MoneFonts.serif(size: 3 * scale, color: MoneTokens.gold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tpStar.paint(canvas, yaounde - Offset(tpStar.width / 2, tpStar.height / 2));

    // Compass N
    final compassCenter = xy(86, 8);
    canvas.drawCircle(compassCenter, 4 * scale, Paint()..color = Colors.black.withOpacity(0.4));
    canvas.drawCircle(compassCenter, 4 * scale, Paint()
      ..color = MoneTokens.gold.withOpacity(0.4)
      ..style = PaintingStyle.stroke ..strokeWidth = 0.3 * scale);
    final diamond = Path()
      ..moveTo(compassCenter.dx, compassCenter.dy - 3 * scale)
      ..lineTo(compassCenter.dx + 1 * scale, compassCenter.dy)
      ..lineTo(compassCenter.dx, compassCenter.dy + 3 * scale)
      ..lineTo(compassCenter.dx - 1 * scale, compassCenter.dy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = MoneTokens.gold);
    final tpN = TextPainter(
      text: TextSpan(text: 'N',
        style: MoneFonts.mono(size: 1.8 * scale, weight: FontWeight.w700, color: MoneTokens.gold)),
      textDirection: TextDirection.ltr,
    )..layout();
    tpN.paint(canvas, compassCenter - Offset(tpN.width / 2, 8 * scale));

    // Scale 200 km
    final scaleStart = xy(6, 144);
    final scaleEnd = xy(18, 144);
    final scaleLine = Paint()
      ..color = MoneTokens.goldSoft.withOpacity(0.6)
      ..strokeWidth = 0.3 * scale;
    canvas.drawLine(scaleStart, scaleEnd, scaleLine);
    canvas.drawLine(scaleStart + const Offset(0, -2), scaleStart + const Offset(0, 2), scaleLine);
    canvas.drawLine(scaleEnd + const Offset(0, -2), scaleEnd + const Offset(0, 2), scaleLine);
  }

  @override
  bool shouldRepaint(covariant _CameroonPainter old) => old.pins != pins;
}

class _City {
  final String name;
  final double x;
  final double y;
  const _City(this.name, this.x, this.y);
}

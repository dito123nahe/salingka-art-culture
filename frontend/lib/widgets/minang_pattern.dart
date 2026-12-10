import 'package:flutter/material.dart';

/// Ornamen geometris halus bernuansa songket/pucuk rebung Minang.
class SongketPatternPainter extends CustomPainter {
  final Color color;
  final double spacing;

  const SongketPatternPainter({
    this.color = Colors.white,
    this.spacing = 28,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    final half = spacing / 2;
    for (double y = -spacing; y < size.height + spacing; y += spacing) {
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        final diamond = Path()
          ..moveTo(x + half, y)
          ..lineTo(x + spacing, y + half)
          ..lineTo(x + half, y + spacing)
          ..lineTo(x, y + half)
          ..close();
        canvas.drawPath(diamond, stroke);

        final inner = Path()
          ..moveTo(x + half, y + half * 0.45)
          ..lineTo(x + half * 1.55, y + half)
          ..lineTo(x + half, y + half * 1.55)
          ..lineTo(x + half * 0.45, y + half)
          ..close();
        canvas.drawPath(inner, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SongketPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing;
}

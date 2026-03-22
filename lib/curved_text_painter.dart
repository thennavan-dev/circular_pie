import 'dart:math' as math;
import 'package:flutter/material.dart';

class CurvedTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final double radius;
  final bool clockwise;

  const CurvedTextPainter({
    required this.text,
    required this.style,
    required this.radius,
    this.clockwise = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty) return;
    final center = size.center(Offset.zero);

    final painters = <TextPainter>[];
    for (final char in text.characters) {
      final tp = TextPainter(
        text: TextSpan(text: char, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painters.add(tp);
    }

    final totalWidth = painters.fold<double>(0, (s, tp) => s + tp.width);
    final totalArc = totalWidth / math.max(1.0, radius);
    double angle = -math.pi / 2 - totalArc / 2;

    for (final tp in painters) {
      final charArc = tp.width / math.max(1.0, radius);
      final drawAngle = angle + charArc / 2;

      canvas.save();
      canvas.translate(
        center.dx + radius * math.cos(drawAngle),
        center.dy + radius * math.sin(drawAngle),
      );
      canvas.rotate(clockwise ? drawAngle + math.pi / 2 : drawAngle - math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      angle += charArc;
    }
  }

  @override
  bool shouldRepaint(covariant CurvedTextPainter old) =>
      old.text != text || old.radius != radius || old.clockwise != clockwise;
}

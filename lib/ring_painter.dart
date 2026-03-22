import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ring_chart_segment.dart';
import 'ring_chart_types.dart';

class RingPainter extends CustomPainter {
  final List<RingChartSegment> segments;
  final double total;
  final double strokeWidth;
  final double gapSizeDegrees;
  final double startAngle;
  final RingCapStyle capStyle;
  final RingChartType chartType;
  final double drawProgress;
  final int? highlightedIndex;
  final double highlightScale;
  final bool drawShadows;

  const RingPainter({
    required this.segments,
    required this.total,
    required this.strokeWidth,
    required this.gapSizeDegrees,
    required this.startAngle,
    required this.capStyle,
    required this.chartType,
    required this.drawProgress,
    this.highlightedIndex,
    this.highlightScale = 1.08,
    this.drawShadows = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;

    final center = size.center(Offset.zero);
    final baseRadius = math.min(size.width, size.height) / 2.0;
    final gapRad = gapSizeDegrees * (math.pi / 180);
    final totalSweep = math.pi * 2 * drawProgress;
    final isPie = chartType == RingChartType.pie;

    final paint = Paint()
      ..style = isPie ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true
      ..strokeJoin = StrokeJoin.round;

    double currentAngle = startAngle;
    double drawnSoFar = 0.0;

    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final segStroke = seg.strokeWidth ?? strokeWidth;
      final segGap = seg.gapBefore != null ? seg.gapBefore! * (math.pi / 180) : gapRad;
      final fullSweep = (seg.value / total) * math.pi * 2;

      final remaining = totalSweep - drawnSoFar;
      if (remaining <= 0) break;

      final drawSweep = math.min(fullSweep, remaining);
      final isHighlighted = i == highlightedIndex;
      final midAngle = currentAngle + fullSweep / 2;

      final explode = seg.explodeOffset + (isHighlighted ? segStroke * (highlightScale - 1.0) : 0.0);
      final drawCenter = explode > 0
          ? center + Offset(math.cos(midAngle) * explode, math.sin(midAngle) * explode)
          : center;

      final arcR = isPie ? baseRadius : baseRadius - segStroke / 2;
      final rect = Rect.fromCircle(center: drawCenter, radius: arcR);

      double adjustedSweep;
      double paintStart;

      if (!isPie && capStyle == RingCapStyle.rounded) {
        final capAng = segStroke / math.max(1.0, arcR);
        adjustedSweep = math.max(0.0, drawSweep - segGap - capAng);
        paintStart = currentAngle + (drawSweep - adjustedSweep) / 2;
      } else {
        adjustedSweep = math.max(0.0, drawSweep - segGap);
        paintStart = currentAngle + segGap / 2;
      }

      if (adjustedSweep > 0) {
        if (drawShadows) {
          final shadowPath = isPie
              ? (Path()
                ..moveTo(drawCenter.dx, drawCenter.dy)
                ..arcTo(rect, paintStart, adjustedSweep, false)
                ..close())
              : (Path()..addArc(rect, paintStart, adjustedSweep));
          canvas.drawShadow(shadowPath, Colors.black38, 4, true);
        }

        if (seg.gradient != null) {
          paint.shader = seg.gradient!.createShader(rect);
          paint.color = Colors.white;
        } else {
          paint.shader = null;
          paint.color = seg.color;
        }
        paint.strokeWidth = isHighlighted ? segStroke * highlightScale : segStroke;
        canvas.drawArc(rect, paintStart, adjustedSweep, isPie, paint);
      }

      drawnSoFar += drawSweep;
      currentAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant RingPainter old) =>
      old.drawProgress != drawProgress ||
      old.startAngle != startAngle ||
      old.capStyle != capStyle ||
      old.strokeWidth != strokeWidth ||
      old.gapSizeDegrees != gapSizeDegrees ||
      old.highlightedIndex != highlightedIndex ||
      old.drawShadows != drawShadows ||
      old.chartType != chartType ||
      !_segmentsEqual(old.segments, segments);

  static bool _segmentsEqual(List<RingChartSegment> a, List<RingChartSegment> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value ||
          a[i].color != b[i].color ||
          a[i].strokeWidth != b[i].strokeWidth ||
          a[i].gapBefore != b[i].gapBefore ||
          a[i].explodeOffset != b[i].explodeOffset) return false;
    }
    return true;
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ring_chart_segment.dart';

enum RingCapStyle { rounded, flat }

enum RingConnectorStyle { elbow, straight, none }

enum RingRotateDirection { clockwise, counterClockwise }

enum RingChartType { ring, pie, radialBar, progress }

typedef LabelFormatter = String Function(RingChartSegment segment, double percentage);

typedef ArrowBuilder = Widget Function(Color color, double size);

typedef SegmentTapCallback = void Function(int index, RingChartSegment segment);

class RingChartTypeRenderer {
  static void paint({
    required Canvas canvas,
    required Size size,
    required RingChartType type,
    required List<RingChartSegment> segments,
    required double total,
    required double strokeWidth,
    required double gapSizeDegrees,
    required double startAngle,
    required RingCapStyle capStyle,
    required double drawProgress,
    int? highlightedIndex,
    double highlightStrokeExtra = 8.0,
    double progressValue = 1.0,
    Color progressTrackColor = const Color(0xFFE0E0E0),
  }) {
    switch (type) {
      case RingChartType.ring:
        _paintRing(
          canvas: canvas,
          size: size,
          segments: segments,
          total: total,
          strokeWidth: strokeWidth,
          gapSizeDegrees: gapSizeDegrees,
          startAngle: startAngle,
          capStyle: capStyle,
          drawProgress: drawProgress,
          highlightedIndex: highlightedIndex,
          highlightStrokeExtra: highlightStrokeExtra,
        );
        break;

      case RingChartType.pie:
        _paintPie(
          canvas: canvas,
          size: size,
          segments: segments,
          total: total,
          gapSizeDegrees: gapSizeDegrees,
          startAngle: startAngle,
          drawProgress: drawProgress,
          highlightedIndex: highlightedIndex,
          highlightStrokeExtra: highlightStrokeExtra,
        );
        break;

      case RingChartType.radialBar:
        _paintRadialBar(
          canvas: canvas,
          size: size,
          segments: segments,
          total: total,
          strokeWidth: strokeWidth,
          startAngle: startAngle,
          capStyle: capStyle,
          drawProgress: drawProgress,
          trackColor: progressTrackColor,
        );
        break;

      case RingChartType.progress:
        _paintProgress(
          canvas: canvas,
          size: size,
          segments: segments,
          total: total,
          strokeWidth: strokeWidth,
          startAngle: startAngle,
          capStyle: capStyle,
          drawProgress: drawProgress,
          progressValue: progressValue,
          trackColor: progressTrackColor,
        );
        break;
    }
  }

  static void _paintRing({
    required Canvas canvas,
    required Size size,
    required List<RingChartSegment> segments,
    required double total,
    required double strokeWidth,
    required double gapSizeDegrees,
    required double startAngle,
    required RingCapStyle capStyle,
    required double drawProgress,
    int? highlightedIndex,
    double highlightStrokeExtra = 8.0,
  }) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2.0;
    final gapRad = gapSizeDegrees * (math.pi / 180);
    final totalSweep = math.pi * 2 * drawProgress;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true;

    double currentAngle = startAngle;
    double drawnSoFar = 0.0;

    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final isHighlighted = i == highlightedIndex;
      final segStroke = (seg.strokeWidth ?? strokeWidth) + (isHighlighted ? highlightStrokeExtra : 0.0);
      final segGap = seg.gapBefore != null ? seg.gapBefore! * (math.pi / 180) : gapRad;
      final fullSweep = (seg.value / total) * math.pi * 2;
      final midAngle = currentAngle + fullSweep / 2;

      final remaining = totalSweep - drawnSoFar;
      if (remaining <= 0) break;

      final drawSweep = math.min(fullSweep, remaining);
      final arcRadius = radius - segStroke / 2;
      final rect = Rect.fromCircle(center: center, radius: arcRadius);

      double adjustedSweep;
      double paintStart;

      if (capStyle == RingCapStyle.rounded) {
        final capAng = segStroke / math.max(1.0, arcRadius);
        adjustedSweep = math.max(0.0, drawSweep - segGap - capAng);
        paintStart = currentAngle + (drawSweep - adjustedSweep) / 2;
      } else {
        adjustedSweep = math.max(0.0, drawSweep - segGap);
        paintStart = currentAngle + segGap / 2;
      }

      if (adjustedSweep > 0) {
        final explodeX = math.cos(midAngle) * seg.explodeOffset;
        final explodeY = math.sin(midAngle) * seg.explodeOffset;
        final explodedRect = Rect.fromCircle(
          center: center + Offset(explodeX, explodeY),
          radius: arcRadius,
        );

        paint.strokeWidth = segStroke;

        if (seg.gradient != null) {
          paint.shader = seg.gradient!.createShader(
            Rect.fromCircle(center: center, radius: arcRadius + segStroke / 2),
          );
        } else {
          paint.shader = null;
          paint.color = seg.color;
        }

        if (isHighlighted) {
          canvas.drawArc(
            explodedRect, paintStart, adjustedSweep, false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = paint.strokeCap
              ..strokeWidth = segStroke + 4
              ..color = seg.color.withOpacity(0.25)
              ..isAntiAlias = true,
          );
        }

        canvas.drawArc(explodedRect, paintStart, adjustedSweep, false, paint);
      }

      drawnSoFar += drawSweep;
      currentAngle += fullSweep;
    }
  }

  static void _paintPie({
    required Canvas canvas,
    required Size size,
    required List<RingChartSegment> segments,
    required double total,
    required double gapSizeDegrees,
    required double startAngle,
    required double drawProgress,
    int? highlightedIndex,
    double highlightStrokeExtra = 8.0,
  }) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2.0;
    final gapRad = gapSizeDegrees * (math.pi / 180);
    final totalSweep = math.pi * 2 * drawProgress;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    double currentAngle = startAngle;
    double drawnSoFar = 0.0;

    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final isHighlighted = i == highlightedIndex;
      final fullSweep = (seg.value / total) * math.pi * 2;
      final midAngle = currentAngle + fullSweep / 2;

      final remaining = totalSweep - drawnSoFar;
      if (remaining <= 0) break;

      final drawSweep = math.min(fullSweep, remaining);
      final adjustedSweep = math.max(0.0, drawSweep - gapRad);
      final paintStart = currentAngle + gapRad / 2;

      if (adjustedSweep > 0) {
        final explodeX = math.cos(midAngle) * (seg.explodeOffset + (isHighlighted ? highlightStrokeExtra : 0.0));
        final explodeY = math.sin(midAngle) * (seg.explodeOffset + (isHighlighted ? highlightStrokeExtra : 0.0));
        final explodedCenter = center + Offset(explodeX, explodeY);

        if (seg.gradient != null) {
          paint.shader = seg.gradient!.createShader(
            Rect.fromCircle(center: explodedCenter, radius: radius),
          );
        } else {
          paint.shader = null;
          paint.color = seg.color;
        }

        canvas.drawArc(
          Rect.fromCircle(center: explodedCenter, radius: radius),
          paintStart, adjustedSweep, true, paint,
        );
      }

      drawnSoFar += drawSweep;
      currentAngle += fullSweep;
    }
  }

  static void _paintRadialBar({
    required Canvas canvas,
    required Size size,
    required List<RingChartSegment> segments,
    required double total,
    required double strokeWidth,
    required double startAngle,
    required RingCapStyle capStyle,
    required double drawProgress,
    required Color trackColor,
  }) {
    final center = size.center(Offset.zero);
    final maxRadius = math.min(size.width, size.height) / 2.0;
    final count = segments.length;
    if (count == 0) return;

    final spacing = 4.0;
    final barStroke = (maxRadius - spacing * (count - 1)) / count;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = barStroke
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..color = trackColor
      ..isAntiAlias = true;

    final barPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = barStroke
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true;

    for (int i = 0; i < count; i++) {
      final seg = segments[i];
      final arcRadius = maxRadius - barStroke / 2 - i * (barStroke + spacing);
      final rect = Rect.fromCircle(center: center, radius: arcRadius);
      final fillSweep = (seg.value / total) * math.pi * 2 * drawProgress;

      canvas.drawArc(rect, startAngle, math.pi * 2, false, trackPaint);

      if (fillSweep > 0) {
        if (seg.gradient != null) {
          barPaint.shader = seg.gradient!.createShader(
            Rect.fromCircle(center: center, radius: arcRadius),
          );
        } else {
          barPaint.shader = null;
          barPaint.color = seg.color;
        }
        canvas.drawArc(rect, startAngle, fillSweep, false, barPaint);
      }
    }
  }

  static void _paintProgress({
    required Canvas canvas,
    required Size size,
    required List<RingChartSegment> segments,
    required double total,
    required double strokeWidth,
    required double startAngle,
    required RingCapStyle capStyle,
    required double drawProgress,
    required double progressValue,
    required Color trackColor,
  }) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2.0 - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true;

    canvas.drawArc(rect, startAngle, math.pi * 2, false, trackPaint);

    if (segments.isEmpty) return;

    final fillSweep = math.pi * 2 * progressValue * drawProgress;
    if (fillSweep <= 0) return;

    final seg = segments.first;
    final barPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = capStyle == RingCapStyle.rounded ? StrokeCap.round : StrokeCap.butt
      ..isAntiAlias = true;

    if (seg.gradient != null) {
      barPaint.shader = seg.gradient!.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    } else {
      barPaint.color = seg.color;
    }

    canvas.drawArc(rect, startAngle, fillSweep, false, barPaint);
  }
}
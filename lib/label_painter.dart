import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ring_chart_segment.dart';
import 'ring_chart_types.dart';

class LabelsPainter extends CustomPainter {
  final List<RingChartSegment> segments;
  final double total;
  final double chartSize;
  final double totalSize;
  final double startAngle;
  final RingConnectorStyle connectorStyle;
  final bool showArrow;
  final Color arrowColor;
  final TextStyle labelStyle;
  final double leaderLength;
  final LabelFormatter? labelFormatter;

  const LabelsPainter({
    required this.segments,
    required this.total,
    required this.chartSize,
    required this.totalSize,
    required this.startAngle,
    required this.connectorStyle,
    required this.showArrow,
    required this.arrowColor,
    required this.labelStyle,
    required this.leaderLength,
    this.labelFormatter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;

    final stackCenter = totalSize / 2;
    final chartRadius = chartSize / 2;

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.black54
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    final List<_LabelInfo> labels = [];
    double currentAngle = startAngle;

    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final fullSweep = (seg.value / total) * math.pi * 2;
      final midAngle = currentAngle + fullSweep / 2;
      final pct = (seg.value / total) * 100;

      final outerPt = Offset(
        stackCenter + math.cos(midAngle) * chartRadius,
        stackCenter + math.sin(midAngle) * chartRadius,
      );
      final leaderPt = Offset(
        stackCenter + math.cos(midAngle) * (chartRadius + leaderLength),
        stackCenter + math.sin(midAngle) * (chartRadius + leaderLength),
      );
      final sign = math.cos(midAngle) >= 0 ? 1.0 : -1.0;
      final rawLabel = seg.label ?? seg.value.toStringAsFixed(1);
      final text = labelFormatter != null ? labelFormatter!(seg, pct) : rawLabel;

      labels.add(_LabelInfo(
        outerPt: outerPt,
        leaderPt: leaderPt,
        resolvedLeaderPt: leaderPt,
        sign: sign,
        text: text,
        color: seg.color,
        midAngle: midAngle,
      ));
      currentAngle += fullSweep;
    }

    _resolveOverlaps(labels);

    for (final info in labels) {
      dotPaint.color = info.color;
      canvas.drawCircle(info.outerPt, 3.5, dotPaint);

      final tp = TextPainter(
        text: TextSpan(text: info.text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      if (connectorStyle == RingConnectorStyle.elbow) {
        final tailEndX = info.resolvedLeaderPt.dx + info.sign * 12.0;
        final path = Path()
          ..moveTo(info.outerPt.dx, info.outerPt.dy)
          ..lineTo(info.resolvedLeaderPt.dx, info.resolvedLeaderPt.dy)
          ..lineTo(tailEndX, info.resolvedLeaderPt.dy);
        canvas.drawPath(path, linePaint);
        if (showArrow) {
          _drawArrow(canvas, Offset(tailEndX, info.resolvedLeaderPt.dy), Offset(info.sign, 0), arrowColor);
        }
        final dx = tailEndX + (info.sign > 0 ? 5.0 : -5.0 - tp.width);
        tp.paint(canvas, Offset(dx, info.resolvedLeaderPt.dy - tp.height / 2));
      } else {
        canvas.drawLine(info.outerPt, info.resolvedLeaderPt, linePaint);
        if (showArrow) {
          _drawArrow(canvas, info.resolvedLeaderPt, info.resolvedLeaderPt - info.outerPt, arrowColor);
        }
        final extra = info.resolvedLeaderPt +
            Offset(math.cos(info.midAngle) * 8, math.sin(info.midAngle) * 8);
        final dx = extra.dx + (info.sign > 0 ? 5.0 : -5.0 - tp.width);
        tp.paint(canvas, Offset(dx, extra.dy - tp.height / 2));
      }
    }
  }

  void _resolveOverlaps(List<_LabelInfo> labels) {
    const minSpacing = 18.0;
    for (int pass = 0; pass < 3; pass++) {
      for (int i = 0; i < labels.length; i++) {
        for (int j = i + 1; j < labels.length; j++) {
          if (labels[i].sign != labels[j].sign) continue;
          final dy = (labels[j].resolvedLeaderPt.dy - labels[i].resolvedLeaderPt.dy).abs();
          if (dy < minSpacing) {
            final push = (minSpacing - dy) / 2 + 1;
            labels[i] = labels[i].withLeaderY(labels[i].resolvedLeaderPt.dy - push);
            labels[j] = labels[j].withLeaderY(labels[j].resolvedLeaderPt.dy + push);
          }
        }
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset tip, Offset dir, Color color) {
    final len = dir.distance;
    if (len < 0.0001) return;
    final nd = dir / len;
    const al = 8.0;
    const aw = 5.0;
    final base = tip - nd * al;
    final perp = Offset(-nd.dy, nd.dx);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((base + perp * (aw / 2)).dx, (base + perp * (aw / 2)).dy)
      ..lineTo((base - perp * (aw / 2)).dx, (base - perp * (aw / 2)).dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant LabelsPainter old) =>
      old.startAngle != startAngle ||
      old.segments.length != segments.length ||
      old.showArrow != showArrow ||
      old.arrowColor != arrowColor ||
      old.connectorStyle != connectorStyle;
}

class _LabelInfo {
  final Offset outerPt;
  final Offset leaderPt;
  final Offset resolvedLeaderPt;
  final double sign;
  final String text;
  final Color color;
  final double midAngle;

  const _LabelInfo({
    required this.outerPt,
    required this.leaderPt,
    required this.resolvedLeaderPt,
    required this.sign,
    required this.text,
    required this.color,
    required this.midAngle,
  });

  _LabelInfo withLeaderY(double y) => _LabelInfo(
        outerPt: outerPt,
        leaderPt: leaderPt,
        resolvedLeaderPt: Offset(resolvedLeaderPt.dx, y),
        sign: sign,
        text: text,
        color: color,
        midAngle: midAngle,
      );
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ring_chart_segment.dart';
import 'ring_chart_controller.dart';
import 'ring_chart_types.dart';
import 'ring_painter.dart';
import 'label_painter.dart';
import 'curved_text_painter.dart';

export 'ring_chart_segment.dart';
export 'ring_chart_controller.dart';
export 'ring_chart_types.dart';

class RingChart extends StatefulWidget {
  final List<RingChartSegment> segments;
  final double size;
  final double strokeWidth;
  final double gapSize;
  final RingCapStyle capStyle;
  final RingChartType chartType;
  final bool drawShadows;

  final Widget? center;
  final String? centerText;
  final TextStyle? centerTextStyle;

  final String? curvedText;
  final TextStyle? curvedTextStyle;
  final double curvedTextRadius;
  final bool curvedTextClockwise;

  final double startAngle;

  final bool showLabels;
  final TextStyle? labelStyle;
  final double leaderLength;
  final RingConnectorStyle connectorStyle;
  final bool showConnectorArrow;
  final Color? arrowColor;
  final ArrowBuilder? customArrowBuilder;
  final LabelFormatter? labelFormatter;

  final bool showLegend;
  final TextStyle? legendTextStyle;

  final bool showTooltip;
  final Widget Function(int index, RingChartSegment seg, double pct)? tooltipBuilder;

  final bool animate;
  final Duration animationDuration;
  final Curve animationCurve;
  final Duration animationDelay;
  final bool reverseAnimation;

  final bool continuousRotation;
  final RingRotateDirection rotateDirection;
  final double rotateSpeed;
  final Duration spinDuration;
  final Duration spinPauseDuration;

  final double highlightScale;
  final SegmentTapCallback? onSegmentTap;
  final RingChartController? controller;

  const RingChart({
    Key? key,
    required this.segments,
    this.size = 220,
    this.strokeWidth = 28,
    this.gapSize = 6.0,
    this.capStyle = RingCapStyle.rounded,
    this.chartType = RingChartType.ring,
    this.drawShadows = false,
    this.center,
    this.centerText,
    this.centerTextStyle,
    this.curvedText,
    this.curvedTextStyle,
    this.curvedTextRadius = 0,
    this.curvedTextClockwise = true,
    this.startAngle = -math.pi / 2,
    this.showLabels = true,
    this.labelStyle,
    this.leaderLength = 22.0,
    this.connectorStyle = RingConnectorStyle.elbow,
    this.showConnectorArrow = false,
    this.arrowColor,
    this.customArrowBuilder,
    this.labelFormatter,
    this.showLegend = false,
    this.legendTextStyle,
    this.showTooltip = false,
    this.tooltipBuilder,
    this.animate = true,
    this.animationDuration = const Duration(milliseconds: 900),
    this.animationCurve = Curves.easeOutCubic,
    this.animationDelay = Duration.zero,
    this.reverseAnimation = false,
    this.continuousRotation = false,
    this.rotateDirection = RingRotateDirection.clockwise,
    this.rotateSpeed = 1.0,
    this.spinDuration = const Duration(seconds: 3),
    this.spinPauseDuration = const Duration(seconds: 2),
    this.highlightScale = 1.08,
    this.onSegmentTap,
    this.controller,
  }) : super(key: key);

  @override
  State<RingChart> createState() => _RingChartState();
}

class _RingChartState extends State<RingChart> with TickerProviderStateMixin {
  late AnimationController _drawController;
  late Animation<double> _drawAnimation;
  late AnimationController _spinController;

  double _spinRotation = 0.0;
  bool _spinPausing = false;
  int? _hoveredIndex;
  int? _tooltipIndex;
  late double _total;

  @override
  void initState() {
    super.initState();
    _total = _calcTotal();

    _drawController = AnimationController(vsync: this, duration: widget.animationDuration);
    _drawAnimation = CurvedAnimation(parent: _drawController, curve: widget.animationCurve);

    _spinController = AnimationController(vsync: this, duration: widget.spinDuration)
      ..addListener(_onSpinTick)
      ..addStatusListener(_onSpinStatus);

    if (widget.animate) {
      if (widget.animationDelay == Duration.zero) {
        widget.reverseAnimation ? _drawController.reverse(from: 1.0) : _drawController.forward();
      } else {
        Future.delayed(widget.animationDelay, () {
          if (mounted) widget.reverseAnimation ? _drawController.reverse(from: 1.0) : _drawController.forward();
        });
      }
    } else {
      _drawController.value = 1.0;
    }

    if (widget.continuousRotation) _spinController.forward();
    widget.controller?.addListener(_onControllerChanged);
  }

  double _calcTotal() => widget.segments.fold<double>(
      0.0, (p, e) => p + (e.value.isFinite && e.value > 0 ? e.value : 0.0));

  void _onSpinTick() {
    if (!mounted) return;
    setState(() {
      final dir = widget.rotateDirection == RingRotateDirection.clockwise ? 1.0 : -1.0;
      _spinRotation = _spinController.value * math.pi * 2 * dir * widget.rotateSpeed;
    });
  }

  void _onSpinStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.continuousRotation && !_spinPausing) {
      _pauseThenSpin();
    }
  }

  Future<void> _pauseThenSpin() async {
    if (!mounted) return;
    setState(() => _spinPausing = true);
    await Future.delayed(widget.spinPauseDuration);
    if (!mounted) return;
    setState(() => _spinPausing = false);
    _spinController.forward(from: 0.0);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(RingChart old) {
    super.didUpdateWidget(old);
    final newTotal = _calcTotal();
    if (newTotal != _total || old.segments.length != widget.segments.length) {
      _total = newTotal;
      _drawController.forward(from: 0);
    }
    if (widget.continuousRotation && !_spinController.isAnimating && !_spinPausing) {
      _spinController.forward(from: 0.0);
    } else if (!widget.continuousRotation && _spinController.isAnimating) {
      _spinController.stop();
    }
    old.controller?.removeListener(_onControllerChanged);
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _drawController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  double get _totalRotation =>
      widget.startAngle + _spinRotation + (widget.controller?.rotation ?? 0.0);

  int? get _effectiveHighlight => widget.controller?.highlightedIndex ?? _hoveredIndex;

  int? _hitTest(Offset localPos) {
    if (_total <= 0) return null;
    final extraPad = widget.leaderLength * 2 + 80;
    final totalSize = widget.size + extraPad;
    final center = Offset(totalSize / 2, totalSize / 2);
    final chartRadius = widget.size / 2;
    final delta = localPos - center;
    final dist = delta.distance;
    final half = widget.strokeWidth / 2;
    if (dist < chartRadius - half - 4 || dist > chartRadius + half + 4) return null;

    double angle = math.atan2(delta.dy, delta.dx);
    double ref = _totalRotation % (math.pi * 2);
    if (angle < ref) angle += math.pi * 2;

    double cur = ref;
    for (int i = 0; i < widget.segments.length; i++) {
      final sweep = (widget.segments[i].value / _total) * math.pi * 2;
      if (angle >= cur && angle < cur + sweep) return i;
      cur += sweep;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _drawAnimation,
      builder: (_, __) {
        final extraPad = widget.leaderLength * 2 + 80;
        final totalSize = widget.size + extraPad;
        final showLabels = widget.showLabels &&
            widget.connectorStyle != RingConnectorStyle.none &&
            _drawAnimation.value >= 1.0;

        Widget chart = SizedBox(
          width: totalSize,
          height: totalSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RepaintBoundary(
                child: GestureDetector(
                  onTapDown: (d) {
                    final idx = _hitTest(d.localPosition);
                    if (idx != null) {
                      final pct = (widget.segments[idx].value / _total) * 100;
                      widget.onSegmentTap?.call(idx, widget.segments[idx]);
                      if (widget.showTooltip) setState(() => _tooltipIndex = idx);
                    } else if (widget.showTooltip) {
                      setState(() => _tooltipIndex = null);
                    }
                  },
                  onPanUpdate: (d) {
                    final idx = _hitTest(d.localPosition);
                    if (idx != _hoveredIndex) setState(() => _hoveredIndex = idx);
                  },
                  onPanEnd: (_) => setState(() => _hoveredIndex = null),
                  child: CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: RingPainter(
                      segments: widget.segments,
                      total: _total,
                      strokeWidth: widget.strokeWidth,
                      gapSizeDegrees: widget.gapSize,
                      startAngle: _totalRotation,
                      capStyle: widget.capStyle,
                      chartType: widget.chartType,
                      drawProgress: _drawAnimation.value,
                      highlightedIndex: _effectiveHighlight,
                      highlightScale: widget.highlightScale,
                      drawShadows: widget.drawShadows,
                    ),
                  ),
                ),
              ),
              if (widget.curvedText != null)
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: CurvedTextPainter(
                    text: widget.curvedText!,
                    style: widget.curvedTextStyle ??
                        const TextStyle(fontSize: 12, color: Colors.black87),
                    radius: widget.curvedTextRadius > 0
                        ? widget.curvedTextRadius
                        : widget.size / 2 - widget.strokeWidth - 10,
                    clockwise: widget.curvedTextClockwise,
                  ),
                ),
              if (widget.center != null) widget.center!,
              if (widget.center == null && widget.centerText != null)
                Text(
                  widget.centerText!,
                  textAlign: TextAlign.center,
                  style: widget.centerTextStyle ??
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              if (_tooltipIndex != null && widget.showTooltip)
                _buildTooltip(_tooltipIndex!),
              if (showLabels)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: LabelsPainter(
                        segments: widget.segments,
                        total: _total,
                        chartSize: widget.size,
                        totalSize: totalSize,
                        startAngle: _totalRotation,
                        connectorStyle: widget.connectorStyle,
                        showArrow: widget.showConnectorArrow,
                        arrowColor: widget.arrowColor ?? Colors.black87,
                        labelStyle: widget.labelStyle ??
                            const TextStyle(fontSize: 12, color: Colors.black87),
                        leaderLength: widget.leaderLength,
                        labelFormatter: widget.labelFormatter,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );

        if (widget.showLegend) {
          return Column(mainAxisSize: MainAxisSize.min, children: [
            chart,
            const SizedBox(height: 12),
            _buildLegend(),
          ]);
        }
        return chart;
      },
    );
  }

  Widget _buildTooltip(int index) {
    final seg = widget.segments[index];
    final pct = _total > 0 ? seg.value / _total * 100 : 0.0;

    if (widget.tooltipBuilder != null) return widget.tooltipBuilder!(index, seg, pct);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black87.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: seg.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            seg.label ?? 'Segment $index',
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ]),
        const SizedBox(height: 2),
        Text(
          '${seg.value.toStringAsFixed(1)}  •  ${pct.toStringAsFixed(1)}%',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ]),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(widget.segments.length, (i) {
        final seg = widget.segments[i];
        final pct = _total > 0 ? (seg.value / _total * 100).toStringAsFixed(1) : '0.0';
        return GestureDetector(
          onTap: () => widget.onSegmentTap?.call(i, seg),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 12, height: 12,
              decoration: BoxDecoration(
                color: seg.color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '${seg.label ?? 'Seg ${i + 1}'} ($pct%)',
              style: widget.legendTextStyle ?? const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ]),
        );
      }),
    );
  }
}

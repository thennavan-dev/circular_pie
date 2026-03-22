import 'package:flutter/material.dart';

class RingChartSegment {
  final double value;
  final Color color;
  final Gradient? gradient;
  final String? label;
  final double? strokeWidth;
  final double? gapBefore;
  final double explodeOffset;
  final IconData? icon;

  const RingChartSegment({
    required this.value,
    required this.color,
    this.gradient,
    this.label,
    this.strokeWidth,
    this.gapBefore,
    this.explodeOffset = 0.0,
    this.icon,
  });

  RingChartSegment copyWith({
    double? value,
    Color? color,
    Gradient? gradient,
    String? label,
    double? strokeWidth,
    double? gapBefore,
    double? explodeOffset,
    IconData? icon,
  }) =>
      RingChartSegment(
        value: value ?? this.value,
        color: color ?? this.color,
        gradient: gradient ?? this.gradient,
        label: label ?? this.label,
        strokeWidth: strokeWidth ?? this.strokeWidth,
        gapBefore: gapBefore ?? this.gapBefore,
        explodeOffset: explodeOffset ?? this.explodeOffset,
        icon: icon ?? this.icon,
      );
}

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

/// Spacing scale in logical pixels, used for padding and gaps.
@immutable
class NeoSpacing with Diagnosticable {
  /// Creates a spacing scale. Defaults follow a 4 px grid.
  const NeoSpacing({
    this.xxs = 4,
    this.xs = 8,
    this.sm = 12,
    this.md = 16,
    this.lg = 24,
    this.xl = 32,
    this.xxl = 48,
    this.screen = 20,
  });

  /// The default scale.
  static const defaults = NeoSpacing();

  /// 4 by default.
  final double xxs;

  /// 8 by default.
  final double xs;

  /// 12 by default.
  final double sm;

  /// 16 by default.
  final double md;

  /// 24 by default.
  final double lg;

  /// 32 by default.
  final double xl;

  /// 48 by default.
  final double xxl;

  /// Horizontal padding of screen content; 20 by default.
  final double screen;

  /// Returns a copy with the given values replaced.
  NeoSpacing copyWith({
    double? xxs,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? screen,
  }) {
    return NeoSpacing(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      screen: screen ?? this.screen,
    );
  }

  /// Returns a copy with every value multiplied by [factor], for denser or
  /// roomier layouts.
  NeoSpacing scale(double factor) {
    return NeoSpacing(
      xxs: xxs * factor,
      xs: xs * factor,
      sm: sm * factor,
      md: md * factor,
      lg: lg * factor,
      xl: xl * factor,
      xxl: xxl * factor,
      screen: screen * factor,
    );
  }

  /// Linearly interpolates between two scales.
  static NeoSpacing lerp(NeoSpacing a, NeoSpacing b, double t) {
    if (identical(a, b)) return a;
    double d(double x, double y) => lerpDouble(x, y, t)!;
    return NeoSpacing(
      xxs: d(a.xxs, b.xxs),
      xs: d(a.xs, b.xs),
      sm: d(a.sm, b.sm),
      md: d(a.md, b.md),
      lg: d(a.lg, b.lg),
      xl: d(a.xl, b.xl),
      xxl: d(a.xxl, b.xxl),
      screen: d(a.screen, b.screen),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoSpacing &&
        other.xxs == xxs &&
        other.xs == xs &&
        other.sm == sm &&
        other.md == md &&
        other.lg == lg &&
        other.xl == xl &&
        other.xxl == xxl &&
        other.screen == screen;
  }

  @override
  int get hashCode => Object.hash(xxs, xs, sm, md, lg, xl, xxl, screen);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoSpacing.defaults;
    properties
      ..add(DoubleProperty('xxs', xxs, defaultValue: d.xxs))
      ..add(DoubleProperty('xs', xs, defaultValue: d.xs))
      ..add(DoubleProperty('sm', sm, defaultValue: d.sm))
      ..add(DoubleProperty('md', md, defaultValue: d.md))
      ..add(DoubleProperty('lg', lg, defaultValue: d.lg))
      ..add(DoubleProperty('xl', xl, defaultValue: d.xl))
      ..add(DoubleProperty('xxl', xxl, defaultValue: d.xxl))
      ..add(DoubleProperty('screen', screen, defaultValue: d.screen));
  }
}

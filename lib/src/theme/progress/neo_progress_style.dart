import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoProgressBar`, `NeoStepsProgress` and `NeoSpinner`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.progress`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoProgressStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoProgressStyle({
    this.trackColor,
    this.fillColor,
    this.doneColor,
    this.activeColor,
    this.borderColor,
    this.borderWidth,
    this.thinBorderWidth,
    this.radius,
    this.height,
    this.stepHeight,
    this.gap,
    this.spinnerSize,
  });

  /// Fill of the empty part of a bar, of the upcoming steps and of
  /// the resting spinner squares.
  final Color? trackColor;

  /// Fill of the done part of a bar, and of the current step.
  final Color? fillColor;

  /// Fill of the done steps.
  final Color? doneColor;

  /// Fill of the lit spinner square.
  final Color? activeColor;

  /// Color of the borders.
  final Color? borderColor;

  /// Width of a bar's border.
  final double? borderWidth;

  /// Width of the borders of the steps and the spinner squares.
  final double? thinBorderWidth;

  /// Corner radius of a bar and of the squares.
  final double? radius;

  /// Height of a bar, its border included.
  final double? height;

  /// Height of a step.
  final double? stepHeight;

  /// Space between two steps, and between two spinner squares.
  final double? gap;

  /// Side of a spinner square.
  final double? spinnerSize;

  /// Returns a copy with the given properties replaced.
  NeoProgressStyle copyWith({
    Color? trackColor,
    Color? fillColor,
    Color? doneColor,
    Color? activeColor,
    Color? borderColor,
    double? borderWidth,
    double? thinBorderWidth,
    double? radius,
    double? height,
    double? stepHeight,
    double? gap,
    double? spinnerSize,
  }) {
    return NeoProgressStyle(
      trackColor: trackColor ?? this.trackColor,
      fillColor: fillColor ?? this.fillColor,
      doneColor: doneColor ?? this.doneColor,
      activeColor: activeColor ?? this.activeColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      thinBorderWidth: thinBorderWidth ?? this.thinBorderWidth,
      radius: radius ?? this.radius,
      height: height ?? this.height,
      stepHeight: stepHeight ?? this.stepHeight,
      gap: gap ?? this.gap,
      spinnerSize: spinnerSize ?? this.spinnerSize,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoProgressStyle merge(NeoProgressStyle? other) {
    if (other == null) return this;
    return NeoProgressStyle(
      trackColor: trackColor ?? other.trackColor,
      fillColor: fillColor ?? other.fillColor,
      doneColor: doneColor ?? other.doneColor,
      activeColor: activeColor ?? other.activeColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      thinBorderWidth: thinBorderWidth ?? other.thinBorderWidth,
      radius: radius ?? other.radius,
      height: height ?? other.height,
      stepHeight: stepHeight ?? other.stepHeight,
      gap: gap ?? other.gap,
      spinnerSize: spinnerSize ?? other.spinnerSize,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoProgressStyle? lerp(
    NeoProgressStyle? a,
    NeoProgressStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoProgressStyle(
      trackColor: both(a.trackColor, b.trackColor, Color.lerp),
      fillColor: both(a.fillColor, b.fillColor, Color.lerp),
      doneColor: both(a.doneColor, b.doneColor, Color.lerp),
      activeColor: both(a.activeColor, b.activeColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      thinBorderWidth: both(a.thinBorderWidth, b.thinBorderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      height: both(a.height, b.height, lerpDouble),
      stepHeight: both(a.stepHeight, b.stepHeight, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      spinnerSize: both(a.spinnerSize, b.spinnerSize, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoProgressStyle &&
        other.trackColor == trackColor &&
        other.fillColor == fillColor &&
        other.doneColor == doneColor &&
        other.activeColor == activeColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.thinBorderWidth == thinBorderWidth &&
        other.radius == radius &&
        other.height == height &&
        other.stepHeight == stepHeight &&
        other.gap == gap &&
        other.spinnerSize == spinnerSize;
  }

  @override
  int get hashCode => Object.hash(
    trackColor,
    fillColor,
    doneColor,
    activeColor,
    borderColor,
    borderWidth,
    thinBorderWidth,
    radius,
    height,
    stepHeight,
    gap,
    spinnerSize,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null))
      ..add(ColorProperty('fillColor', fillColor, defaultValue: null))
      ..add(ColorProperty('doneColor', doneColor, defaultValue: null))
      ..add(ColorProperty('activeColor', activeColor, defaultValue: null))
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(
        DoubleProperty('thinBorderWidth', thinBorderWidth, defaultValue: null),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('stepHeight', stepHeight, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('spinnerSize', spinnerSize, defaultValue: null));
  }
}

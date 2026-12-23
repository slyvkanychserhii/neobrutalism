import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Sizes that define the neobrutalist look: stroke, corner radius, hard
/// shadow, and minimum sizes for touch and icons.
@immutable
class NeoMetrics with Diagnosticable {
  /// Creates metrics. Defaults give the classic sharp look.
  const NeoMetrics({
    this.borderWidth = 3,
    this.borderWidthThin = 2,
    this.radius = 0,
    this.shadowOffset = const Offset(6, 6),
    this.shadowOffsetSmall = const Offset(4, 4),
    this.minTapTarget = 44,
    this.iconSize = 24,
    this.focusRingWidth = 3,
    this.focusRingGap = 3,
    this.pressDepth = 0.5,
  }) : assert(borderWidth >= 0, 'borderWidth must not be negative'),
       assert(borderWidthThin >= 0, 'borderWidthThin must not be negative'),
       assert(radius >= 0, 'radius must not be negative'),
       assert(minTapTarget >= 0, 'minTapTarget must not be negative'),
       assert(iconSize >= 0, 'iconSize must not be negative'),
       assert(focusRingWidth >= 0, 'focusRingWidth must not be negative'),
       assert(focusRingGap >= 0, 'focusRingGap must not be negative'),
       assert(
         pressDepth >= 0 && pressDepth <= 1,
         'pressDepth must be between 0 and 1',
       );

  /// The classic look: sharp corners, 3 px borders, 6 px shadows.
  static const classic = NeoMetrics();

  /// Main border width of boxes and controls.
  final double borderWidth;

  /// Border width of small elements: chips, badges, dividers.
  final double borderWidthThin;

  /// Corner radius of boxes. 0 is the classic sharp look.
  final double radius;

  /// Offset of the hard shadow of regular boxes.
  final Offset shadowOffset;

  /// Offset of the hard shadow of small elements.
  final Offset shadowOffsetSmall;

  /// Minimum width and height of a tappable area.
  final double minTapTarget;

  /// Default icon size.
  final double iconSize;

  /// Stroke width of the keyboard focus ring.
  final double focusRingWidth;

  /// Gap between a focused box and its focus ring.
  final double focusRingGap;

  /// How far a pressed control moves toward its shadow, as a fraction of
  /// the shadow offset; its shadow disappears. 0.5 moves it halfway, 1
  /// lays it exactly where the shadow was.
  final double pressDepth;

  /// The room a surface keeps for a shadow with [shadowOffset], beside
  /// its box.
  EdgeInsets get shadowInsets => insetsFor(shadowOffset);

  /// The room a surface keeps for a shadow with [offset], beside its box:
  /// on the sides the shadow falls to.
  static EdgeInsets insetsFor(Offset offset) => EdgeInsets.only(
    left: math.max(0, -offset.dx),
    top: math.max(0, -offset.dy),
    right: math.max(0, offset.dx),
    bottom: math.max(0, offset.dy),
  );

  /// Returns a copy with the given values replaced.
  NeoMetrics copyWith({
    double? borderWidth,
    double? borderWidthThin,
    double? radius,
    Offset? shadowOffset,
    Offset? shadowOffsetSmall,
    double? minTapTarget,
    double? iconSize,
    double? focusRingWidth,
    double? focusRingGap,
    double? pressDepth,
  }) {
    return NeoMetrics(
      borderWidth: borderWidth ?? this.borderWidth,
      borderWidthThin: borderWidthThin ?? this.borderWidthThin,
      radius: radius ?? this.radius,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      shadowOffsetSmall: shadowOffsetSmall ?? this.shadowOffsetSmall,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      iconSize: iconSize ?? this.iconSize,
      focusRingWidth: focusRingWidth ?? this.focusRingWidth,
      focusRingGap: focusRingGap ?? this.focusRingGap,
      pressDepth: pressDepth ?? this.pressDepth,
    );
  }

  /// Linearly interpolates between two sets of metrics.
  static NeoMetrics lerp(NeoMetrics a, NeoMetrics b, double t) {
    if (identical(a, b)) return a;
    double d(double x, double y) => lerpDouble(x, y, t)!;
    return NeoMetrics(
      borderWidth: d(a.borderWidth, b.borderWidth),
      borderWidthThin: d(a.borderWidthThin, b.borderWidthThin),
      radius: d(a.radius, b.radius),
      shadowOffset: Offset.lerp(a.shadowOffset, b.shadowOffset, t)!,
      shadowOffsetSmall: Offset.lerp(
        a.shadowOffsetSmall,
        b.shadowOffsetSmall,
        t,
      )!,
      minTapTarget: d(a.minTapTarget, b.minTapTarget),
      iconSize: d(a.iconSize, b.iconSize),
      focusRingWidth: d(a.focusRingWidth, b.focusRingWidth),
      focusRingGap: d(a.focusRingGap, b.focusRingGap),
      pressDepth: d(a.pressDepth, b.pressDepth),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoMetrics &&
        other.borderWidth == borderWidth &&
        other.borderWidthThin == borderWidthThin &&
        other.radius == radius &&
        other.shadowOffset == shadowOffset &&
        other.shadowOffsetSmall == shadowOffsetSmall &&
        other.minTapTarget == minTapTarget &&
        other.iconSize == iconSize &&
        other.focusRingWidth == focusRingWidth &&
        other.focusRingGap == focusRingGap &&
        other.pressDepth == pressDepth;
  }

  @override
  int get hashCode => Object.hash(
    borderWidth,
    borderWidthThin,
    radius,
    shadowOffset,
    shadowOffsetSmall,
    minTapTarget,
    iconSize,
    focusRingWidth,
    focusRingGap,
    pressDepth,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoMetrics.classic;
    properties
      ..add(
        DoubleProperty('borderWidth', borderWidth, defaultValue: d.borderWidth),
      )
      ..add(
        DoubleProperty(
          'borderWidthThin',
          borderWidthThin,
          defaultValue: d.borderWidthThin,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: d.radius))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: d.shadowOffset,
        ),
      )
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffsetSmall',
          shadowOffsetSmall,
          defaultValue: d.shadowOffsetSmall,
        ),
      )
      ..add(
        DoubleProperty(
          'minTapTarget',
          minTapTarget,
          defaultValue: d.minTapTarget,
        ),
      )
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: d.iconSize))
      ..add(
        DoubleProperty(
          'focusRingWidth',
          focusRingWidth,
          defaultValue: d.focusRingWidth,
        ),
      )
      ..add(
        DoubleProperty(
          'focusRingGap',
          focusRingGap,
          defaultValue: d.focusRingGap,
        ),
      )
      ..add(
        DoubleProperty('pressDepth', pressDepth, defaultValue: d.pressDepth),
      );
  }
}

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoDivider`.
///
/// Every property is optional. A divider takes each one from the first
/// source that gives a non-null value: the `style` passed to the divider,
/// `NeoThemeData.divider`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`.
@immutable
class NeoDividerStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoDividerStyle({
    this.color,
    this.thickness,
    this.space,
    this.labelStyle,
    this.gap,
    this.uppercase,
  });

  /// Color of the line.
  final Color? color;

  /// Thickness of the line.
  final double? thickness;

  /// Extent across the line; the line is centred in it.
  final double? space;

  /// Style of the label.
  final TextStyle? labelStyle;

  /// Space between the line and the label.
  final double? gap;

  /// Whether the label is shown in upper case. Screen readers still get
  /// the original text.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoDividerStyle copyWith({
    Color? color,
    double? thickness,
    double? space,
    TextStyle? labelStyle,
    double? gap,
    bool? uppercase,
  }) {
    return NeoDividerStyle(
      color: color ?? this.color,
      thickness: thickness ?? this.thickness,
      space: space ?? this.space,
      labelStyle: labelStyle ?? this.labelStyle,
      gap: gap ?? this.gap,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoDividerStyle merge(NeoDividerStyle? other) {
    if (other == null) return this;
    return NeoDividerStyle(
      color: color ?? other.color,
      thickness: thickness ?? other.thickness,
      space: space ?? other.space,
      labelStyle: labelStyle ?? other.labelStyle,
      gap: gap ?? other.gap,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoDividerStyle? lerp(
    NeoDividerStyle? a,
    NeoDividerStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoDividerStyle(
      color: both(a.color, b.color, Color.lerp),
      thickness: both(a.thickness, b.thickness, lerpDouble),
      space: both(a.space, b.space, lerpDouble),
      labelStyle: both(a.labelStyle, b.labelStyle, TextStyle.lerp),
      gap: both(a.gap, b.gap, lerpDouble),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoDividerStyle &&
        other.color == color &&
        other.thickness == thickness &&
        other.space == space &&
        other.labelStyle == labelStyle &&
        other.gap == gap &&
        other.uppercase == uppercase;
  }

  @override
  int get hashCode =>
      Object.hash(color, thickness, space, labelStyle, gap, uppercase);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('thickness', thickness, defaultValue: null))
      ..add(DoubleProperty('space', space, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      );
  }
}

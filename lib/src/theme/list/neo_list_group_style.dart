import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoListGroup`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.listGroup`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoListGroupStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoListGroupStyle({
    this.backgroundColor,
    this.borderColor,
    this.dividerColor,
    this.shadowColor,
    this.titleColor,
    this.shadowOffset,
    this.borderWidth,
    this.dividerWidth,
    this.radius,
    this.titleGap,
    this.titleStyle,
    this.uppercase,
  });

  /// Fill of the group's box.
  final Color? backgroundColor;

  /// Color of the box's border.
  final Color? borderColor;

  /// Color of the lines between the rows.
  final Color? dividerColor;

  /// Color of the box's hard shadow.
  final Color? shadowColor;

  /// Color of the title above the box.
  final Color? titleColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final Offset? shadowOffset;

  /// Width of the box's border.
  final double? borderWidth;

  /// Width of the lines between the rows.
  final double? dividerWidth;

  /// Corner radius of the box.
  final double? radius;

  /// Space between the title and the box.
  final double? titleGap;

  /// Style of the title; its color is replaced by [titleColor].
  final TextStyle? titleStyle;

  /// Whether the title is shown in capitals.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoListGroupStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    Color? dividerColor,
    Color? shadowColor,
    Color? titleColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? dividerWidth,
    double? radius,
    double? titleGap,
    TextStyle? titleStyle,
    bool? uppercase,
  }) {
    return NeoListGroupStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      dividerColor: dividerColor ?? this.dividerColor,
      shadowColor: shadowColor ?? this.shadowColor,
      titleColor: titleColor ?? this.titleColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      dividerWidth: dividerWidth ?? this.dividerWidth,
      radius: radius ?? this.radius,
      titleGap: titleGap ?? this.titleGap,
      titleStyle: titleStyle ?? this.titleStyle,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoListGroupStyle merge(NeoListGroupStyle? other) {
    if (other == null) return this;
    return NeoListGroupStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      dividerColor: dividerColor ?? other.dividerColor,
      shadowColor: shadowColor ?? other.shadowColor,
      titleColor: titleColor ?? other.titleColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      dividerWidth: dividerWidth ?? other.dividerWidth,
      radius: radius ?? other.radius,
      titleGap: titleGap ?? other.titleGap,
      titleStyle: titleStyle ?? other.titleStyle,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoListGroupStyle? lerp(
    NeoListGroupStyle? a,
    NeoListGroupStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoListGroupStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      dividerColor: both(a.dividerColor, b.dividerColor, Color.lerp),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      dividerWidth: both(a.dividerWidth, b.dividerWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      titleGap: both(a.titleGap, b.titleGap, lerpDouble),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoListGroupStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.dividerColor == dividerColor &&
        other.shadowColor == shadowColor &&
        other.titleColor == titleColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.dividerWidth == dividerWidth &&
        other.radius == radius &&
        other.titleGap == titleGap &&
        other.titleStyle == titleStyle &&
        other.uppercase == uppercase;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    dividerColor,
    shadowColor,
    titleColor,
    shadowOffset,
    borderWidth,
    dividerWidth,
    radius,
    titleGap,
    titleStyle,
    uppercase,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(ColorProperty('dividerColor', dividerColor, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('dividerWidth', dividerWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('titleGap', titleGap, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      );
  }
}

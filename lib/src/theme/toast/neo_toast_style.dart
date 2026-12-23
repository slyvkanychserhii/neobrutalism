import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoToast`.
///
/// Every property is optional. A toast resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.toast`, then the built-in defaults for its
/// `NeoToastKind`, derived from `NeoColors` and `NeoMetrics`.
@immutable
class NeoToastStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoToastStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.padding,
    this.margin,
    this.maxWidth,
    this.gap,
    this.iconSize,
    this.textStyle,
  });

  /// Fill of the toast.
  final Color? backgroundColor;

  /// Color of text and icons inside.
  final Color? foregroundColor;

  /// Color of the border.
  final Color? borderColor;

  /// Color of the hard shadow.
  final Color? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final Offset? shadowOffset;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Space between a shown toast and the screen's edges.
  final EdgeInsetsGeometry? margin;

  /// Most a shown toast grows to, shadow included.
  final double? maxWidth;

  /// Space between the icon, the message and the buttons.
  final double? gap;

  /// Size of the icons.
  final double? iconSize;

  /// Style of the message; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoToastStyle copyWith({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Color? shadowColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double? maxWidth,
    double? gap,
    double? iconSize,
    TextStyle? textStyle,
  }) {
    return NeoToastStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      maxWidth: maxWidth ?? this.maxWidth,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoToastStyle merge(NeoToastStyle? other) {
    if (other == null) return this;
    return NeoToastStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      margin: margin ?? other.margin,
      maxWidth: maxWidth ?? other.maxWidth,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoToastStyle? lerp(NeoToastStyle? a, NeoToastStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoToastStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: both(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      margin: both(a.margin, b.margin, EdgeInsetsGeometry.lerp),
      maxWidth: both(a.maxWidth, b.maxWidth, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoToastStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.margin == margin &&
        other.maxWidth == maxWidth &&
        other.gap == gap &&
        other.iconSize == iconSize &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    foregroundColor,
    borderColor,
    shadowColor,
    shadowOffset,
    borderWidth,
    radius,
    padding,
    margin,
    maxWidth,
    gap,
    iconSize,
    textStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(
        ColorProperty('foregroundColor', foregroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'margin',
          margin,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

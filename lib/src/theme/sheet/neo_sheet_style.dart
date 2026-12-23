import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoBottomSheet` and of the barrier behind it.
///
/// Every property is optional. A sheet resolves each one from the first
/// source that gives a non-null value: the `style` passed to the widget,
/// `NeoThemeData.sheet`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`.
@immutable
class NeoSheetStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoSheetStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.barrierColor,
    this.handleColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.padding,
    this.margin,
    this.maxWidth,
    this.textStyle,
  });

  /// Fill of the sheet.
  final Color? backgroundColor;

  /// Color of text and icons inside.
  final Color? foregroundColor;

  /// Color of the border.
  final Color? borderColor;

  /// Color of the hard shadow.
  final Color? shadowColor;

  /// Color laid over the page behind the sheet.
  final Color? barrierColor;

  /// Color of the drag handle.
  final Color? handleColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final Offset? shadowOffset;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Space between the sheet and the screen's edges.
  final EdgeInsetsGeometry? margin;

  /// Most the sheet grows to, shadow included.
  final double? maxWidth;

  /// Default style of the content; its color is replaced by
  /// [foregroundColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoSheetStyle copyWith({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Color? shadowColor,
    Color? barrierColor,
    Color? handleColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double? maxWidth,
    TextStyle? textStyle,
  }) {
    return NeoSheetStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      barrierColor: barrierColor ?? this.barrierColor,
      handleColor: handleColor ?? this.handleColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      maxWidth: maxWidth ?? this.maxWidth,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoSheetStyle merge(NeoSheetStyle? other) {
    if (other == null) return this;
    return NeoSheetStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      barrierColor: barrierColor ?? other.barrierColor,
      handleColor: handleColor ?? other.handleColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      margin: margin ?? other.margin,
      maxWidth: maxWidth ?? other.maxWidth,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoSheetStyle? lerp(NeoSheetStyle? a, NeoSheetStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoSheetStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: both(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      barrierColor: both(a.barrierColor, b.barrierColor, Color.lerp),
      handleColor: both(a.handleColor, b.handleColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      margin: both(a.margin, b.margin, EdgeInsetsGeometry.lerp),
      maxWidth: both(a.maxWidth, b.maxWidth, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoSheetStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.barrierColor == barrierColor &&
        other.handleColor == handleColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.margin == margin &&
        other.maxWidth == maxWidth &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    foregroundColor,
    borderColor,
    shadowColor,
    barrierColor,
    handleColor,
    shadowOffset,
    borderWidth,
    radius,
    padding,
    margin,
    maxWidth,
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
      ..add(ColorProperty('barrierColor', barrierColor, defaultValue: null))
      ..add(ColorProperty('handleColor', handleColor, defaultValue: null))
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
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

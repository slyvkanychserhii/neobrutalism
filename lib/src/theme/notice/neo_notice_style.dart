import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoNotice`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.notice`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
///
/// The icon block's colors come from the notice's kind, unless the
/// notice is given its own.
@immutable
class NeoNoticeStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoNoticeStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.shadowColor,
    this.shadowOffset,
    this.radius,
    this.iconWidth,
    this.iconSize,
    this.titleColor,
    this.titleStyle,
    this.textColor,
    this.textStyle,
    this.padding,
    this.gap,
    this.closeColor,
    this.focusColor,
  });

  /// Fill of the text's block.
  final Color? backgroundColor;

  /// Color of the border and of the line after the icon.
  final Color? borderColor;

  /// Width of the border and of the line after the icon.
  final double? borderWidth;

  /// Color of the shadow.
  final Color? shadowColor;

  /// Offset of the shadow; none at zero.
  final Offset? shadowOffset;

  /// Corner radius.
  final double? radius;

  /// Width of the icon's block.
  final double? iconWidth;

  /// Size of the icon.
  final double? iconSize;

  /// Color of the title.
  final Color? titleColor;

  /// Style of the title, in capitals.
  final TextStyle? titleStyle;

  /// Color of the text under the title.
  final Color? textColor;

  /// Style of the text under the title.
  final TextStyle? textStyle;

  /// Space around the texts, and above the icon.
  final EdgeInsetsGeometry? padding;

  /// Space between the title, the text and the action.
  final double? gap;

  /// Color of the close button's icon; hovered, focused or pressed.
  final WidgetStateProperty<Color?>? closeColor;

  /// Color of the close button's focus ring.
  final Color? focusColor;

  /// Returns a copy with the given properties replaced.
  NeoNoticeStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    double? borderWidth,
    Color? shadowColor,
    Offset? shadowOffset,
    double? radius,
    double? iconWidth,
    double? iconSize,
    Color? titleColor,
    TextStyle? titleStyle,
    Color? textColor,
    TextStyle? textStyle,
    EdgeInsetsGeometry? padding,
    double? gap,
    WidgetStateProperty<Color?>? closeColor,
    Color? focusColor,
  }) {
    return NeoNoticeStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      radius: radius ?? this.radius,
      iconWidth: iconWidth ?? this.iconWidth,
      iconSize: iconSize ?? this.iconSize,
      titleColor: titleColor ?? this.titleColor,
      titleStyle: titleStyle ?? this.titleStyle,
      textColor: textColor ?? this.textColor,
      textStyle: textStyle ?? this.textStyle,
      padding: padding ?? this.padding,
      gap: gap ?? this.gap,
      closeColor: closeColor ?? this.closeColor,
      focusColor: focusColor ?? this.focusColor,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoNoticeStyle merge(NeoNoticeStyle? other) {
    if (other == null) return this;
    return NeoNoticeStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      radius: radius ?? other.radius,
      iconWidth: iconWidth ?? other.iconWidth,
      iconSize: iconSize ?? other.iconSize,
      titleColor: titleColor ?? other.titleColor,
      titleStyle: titleStyle ?? other.titleStyle,
      textColor: textColor ?? other.textColor,
      textStyle: textStyle ?? other.textStyle,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      closeColor: closeColor ?? other.closeColor,
      focusColor: focusColor ?? other.focusColor,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoNoticeStyle? lerp(NeoNoticeStyle? a, NeoNoticeStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoNoticeStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      radius: both(a.radius, b.radius, lerpDouble),
      iconWidth: both(a.iconWidth, b.iconWidth, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      textColor: both(a.textColor, b.textColor, Color.lerp),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      gap: both(a.gap, b.gap, lerpDouble),
      closeColor: states(a.closeColor, b.closeColor, Color.lerp),
      focusColor: both(a.focusColor, b.focusColor, Color.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoNoticeStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.radius == radius &&
        other.iconWidth == iconWidth &&
        other.iconSize == iconSize &&
        other.titleColor == titleColor &&
        other.titleStyle == titleStyle &&
        other.textColor == textColor &&
        other.textStyle == textStyle &&
        other.padding == padding &&
        other.gap == gap &&
        other.closeColor == closeColor &&
        other.focusColor == focusColor;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    borderWidth,
    shadowColor,
    shadowOffset,
    radius,
    iconWidth,
    iconSize,
    titleColor,
    titleStyle,
    textColor,
    textStyle,
    padding,
    gap,
    closeColor,
    focusColor,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('iconWidth', iconWidth, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('textColor', textColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'closeColor',
          closeColor,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null));
  }
}

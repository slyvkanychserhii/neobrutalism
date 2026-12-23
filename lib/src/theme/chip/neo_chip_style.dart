import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoChip`.
///
/// Every property is optional. A chip resolves each one, for its current
/// [WidgetState]s (selected, hovered, pressed, disabled...), from the first
/// source that gives a non-null value: the `style` passed to the chip,
/// `NeoThemeData.chip`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`. [NeoChipStyle.from] builds a style from
/// plain values that keeps the default disabled look.
@immutable
class NeoChipStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoChipStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.padding,
    this.height,
    this.iconSize,
    this.gap,
    this.textStyle,
    this.uppercase,
  });

  /// A style from plain values that apply to every state except disabled,
  /// which keeps the theme's disabled look.
  factory NeoChipStyle.from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Color? shadowColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    double? height,
    double? iconSize,
    double? gap,
    TextStyle? textStyle,
    bool? uppercase,
  }) {
    return NeoChipStyle(
      backgroundColor: enabledOnly(backgroundColor),
      foregroundColor: enabledOnly(foregroundColor),
      borderColor: enabledOnly(borderColor),
      shadowColor: enabledOnly(shadowColor),
      shadowOffset: enabledOnly(shadowOffset),
      borderWidth: borderWidth,
      radius: radius,
      padding: padding,
      height: height,
      iconSize: iconSize,
      gap: gap,
      textStyle: textStyle,
      uppercase: uppercase,
    );
  }

  /// Fill of the chip.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the label and icons.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none. The chip keeps
  /// room for its resting offset.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Minimum height of the box, border included. With its shadow the
  /// chip is never below `NeoMetrics.minTapTarget`.
  final double? height;

  /// Size of icons, the check mark and the delete mark.
  final double? iconSize;

  /// Space between icons and the label.
  final double? gap;

  /// Style of the label; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Whether the label is shown in upper case. Screen readers still get
  /// the original text.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoChipStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    double? height,
    double? iconSize,
    double? gap,
    TextStyle? textStyle,
    bool? uppercase,
  }) {
    return NeoChipStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      height: height ?? this.height,
      iconSize: iconSize ?? this.iconSize,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoChipStyle merge(NeoChipStyle? other) {
    if (other == null) return this;
    return NeoChipStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      height: height ?? other.height,
      iconSize: iconSize ?? other.iconSize,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoChipStyle? lerp(NeoChipStyle? a, NeoChipStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoChipStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      height: both(a.height, b.height, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoChipStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.height == height &&
        other.iconSize == iconSize &&
        other.gap == gap &&
        other.textStyle == textStyle &&
        other.uppercase == uppercase;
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
    height,
    iconSize,
    gap,
    textStyle,
    uppercase,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'backgroundColor',
          backgroundColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'foregroundColor',
          foregroundColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'borderColor',
          borderColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'shadowColor',
          shadowColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Offset?>>(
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
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      );
  }
}

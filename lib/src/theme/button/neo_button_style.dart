import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Visual properties of `NeoButton`, `NeoIconButton` and `NeoLinkButton`.
///
/// Every property is optional. A button resolves each one, for its current
/// [WidgetState]s, from the first source that gives a non-null value:
///
/// 1. the `style` passed to the button;
/// 2. the variant's style in `NeoButtonThemeData` (e.g. `primary`);
/// 3. `NeoButtonThemeData.style`;
/// 4. the built-in defaults, derived from `NeoColors` and `NeoMetrics`.
///
/// Because resolution is per state, a style that sets only the enabled
/// color keeps the default disabled look. [NeoButtonStyle.from] builds
/// such a style from plain values.
@immutable
class NeoButtonStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoButtonStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.padding,
    this.minimumSize,
    this.iconSize,
    this.gap,
    this.textStyle,
    this.uppercase,
  });

  /// A style from plain values that apply to every state except disabled,
  /// which keeps the theme's disabled look.
  factory NeoButtonStyle.from({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    Color? shadowColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    double? iconSize,
    double? gap,
    TextStyle? textStyle,
    bool? uppercase,
  }) {
    WidgetStateProperty<T?>? enabled<T>(T? value) =>
        value == null ? null : _EnabledOnly<T>(value);
    return NeoButtonStyle(
      backgroundColor: enabled(backgroundColor),
      foregroundColor: enabled(foregroundColor),
      borderColor: enabled(borderColor),
      shadowColor: enabled(shadowColor),
      shadowOffset: enabled(shadowOffset),
      borderWidth: borderWidth,
      radius: radius,
      padding: padding,
      minimumSize: minimumSize,
      iconSize: iconSize,
      gap: gap,
      textStyle: textStyle,
      uppercase: uppercase,
    );
  }

  /// Fill of the button.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the label and icons.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none. Pressing moves the
  /// button by this offset.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Minimum outer size, border included. Never below
  /// `NeoMetrics.minTapTarget`.
  final Size? minimumSize;

  /// Size of icons.
  final double? iconSize;

  /// Space between icons and the label.
  final double? gap;

  /// Style of the label; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Whether a `label` string is shown in upper case. Screen readers still
  /// get the original text.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoButtonStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    double? iconSize,
    double? gap,
    TextStyle? textStyle,
    bool? uppercase,
  }) {
    return NeoButtonStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      minimumSize: minimumSize ?? this.minimumSize,
      iconSize: iconSize ?? this.iconSize,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  ///
  /// Properties are taken whole: a state property set here hides the one
  /// in [other] for every state. Buttons themselves resolve per state.
  NeoButtonStyle merge(NeoButtonStyle? other) {
    if (other == null) return this;
    return NeoButtonStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      minimumSize: minimumSize ?? other.minimumSize,
      iconSize: iconSize ?? other.iconSize,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint instead of fading to
  /// nothing.
  static NeoButtonStyle? lerp(NeoButtonStyle? a, NeoButtonStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;

    T? pick<T>(T? x, T? y) => t < 0.5 ? x : y;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) lerp) =>
        x == null || y == null ? pick(x, y) : lerp(x, y, t);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) lerp,
    ) => x == null || y == null
        ? pick(x, y)
        : WidgetStateProperty.lerp<T?>(
            x,
            y,
            t,
            // Per state, too: a null state value falls through.
            (p, q, t) =>
                p == null || q == null ? (t < 0.5 ? p : q) : lerp(p, q, t),
          );

    return NeoButtonStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      minimumSize: both(a.minimumSize, b.minimumSize, Size.lerp),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoButtonStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.minimumSize == minimumSize &&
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
    minimumSize,
    iconSize,
    gap,
    textStyle,
    uppercase,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    void state<T>(String name, WidgetStateProperty<T?>? value) =>
        properties.add(
          DiagnosticsProperty<WidgetStateProperty<T?>>(
            name,
            value,
            defaultValue: null,
          ),
        );
    state('backgroundColor', backgroundColor);
    state('foregroundColor', foregroundColor);
    state('borderColor', borderColor);
    state('shadowColor', shadowColor);
    state('shadowOffset', shadowOffset);
    properties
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
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: null,
        ),
      )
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

/// A value for every state but [WidgetState.disabled], which resolves to
/// null so the next source supplies the disabled look.
@immutable
class _EnabledOnly<T> implements WidgetStateProperty<T?> {
  const _EnabledOnly(this.value);

  final T value;

  @override
  T? resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? null : value;

  @override
  bool operator ==(Object other) =>
      other is _EnabledOnly<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'enabled: $value';
}

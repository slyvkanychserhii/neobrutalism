import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoSegmentedControl`.
///
/// Every property is optional. The bar resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.segmentedControl`, then the built-in defaults derived
/// from `NeoColors` and `NeoMetrics`. The colors of a segment are resolved
/// for its own [WidgetState]s ([WidgetState.selected] when chosen,
/// hovered, pressed, disabled...); those of the bar for the bar's
/// (disabled when the whole bar is).
@immutable
class NeoSegmentedControlStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoSegmentedControlStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.focusColor,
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

  /// Fill of a segment.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the label and icon of a segment.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the keyboard focus ring inside a segment.
  final WidgetStateProperty<Color?>? focusColor;

  /// Color of the border of the bar and of the lines between
  /// segments.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow of the bar.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow of the bar; [Offset.zero] for none.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Width of the border and of the lines between segments.
  final double? borderWidth;

  /// Corner radius of the bar.
  final double? radius;

  /// Space around the content of a segment.
  final EdgeInsetsGeometry? padding;

  /// Least height of the bar, border included, shadow excluded.
  final double? height;

  /// Size of the icons.
  final double? iconSize;

  /// Space between the icon and the label of a segment.
  final double? gap;

  /// Style of the labels; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Whether the labels are shown in capitals.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoSegmentedControlStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? focusColor,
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
    return NeoSegmentedControlStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      focusColor: focusColor ?? this.focusColor,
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
  NeoSegmentedControlStyle merge(NeoSegmentedControlStyle? other) {
    if (other == null) return this;
    return NeoSegmentedControlStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      focusColor: focusColor ?? other.focusColor,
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
  static NeoSegmentedControlStyle? lerp(
    NeoSegmentedControlStyle? a,
    NeoSegmentedControlStyle? b,
    double t,
  ) {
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
    return NeoSegmentedControlStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      focusColor: states(a.focusColor, b.focusColor, Color.lerp),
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
    return other is NeoSegmentedControlStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.focusColor == focusColor &&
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
    focusColor,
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
          'focusColor',
          focusColor,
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

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoCard`.
///
/// Every property is optional. A card resolves each one, for its current
/// [WidgetState]s, from the first source that gives a non-null value: the
/// `style` passed to the card, `NeoThemeData.card`, then the built-in
/// defaults derived from `NeoColors` and `NeoMetrics`. A card without
/// `onPressed` has no states.
@immutable
class NeoCardStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoCardStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.padding,
    this.textStyle,
  });

  /// Fill of the card.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of text and icons inside.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none. The card keeps
  /// room for its resting offset.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Default style of text inside; its color is replaced by
  /// [foregroundColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoCardStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    TextStyle? textStyle,
  }) {
    return NeoCardStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoCardStyle merge(NeoCardStyle? other) {
    if (other == null) return this;
    return NeoCardStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoCardStyle? lerp(NeoCardStyle? a, NeoCardStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoCardStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoCardStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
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
    textStyle,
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
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

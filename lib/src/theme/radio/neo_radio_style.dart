import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoRadio`.
///
/// Every property is optional. A radio resolves each one, for its current
/// [WidgetState]s ([WidgetState.selected] while on, hovered, pressed,
/// disabled...), from the first source that gives a non-null value: the
/// `style` passed to it, `NeoThemeData.radio`, then the built-in
/// defaults derived from `NeoColors` and `NeoMetrics`.
@immutable
class NeoRadioStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoRadioStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.labelColor,
    this.borderWidth,
    this.size,
    this.dotSize,
    this.gap,
    this.textStyle,
  });

  /// Fill of the circle.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the dot.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Color of the label.
  final WidgetStateProperty<Color?>? labelColor;

  /// Width of the border.
  final double? borderWidth;

  /// Diameter of the circle, border included.
  final double? size;

  /// Diameter of the dot of a selected radio.
  final double? dotSize;

  /// Space between the circle and the label.
  final double? gap;

  /// Style of the label; its color is replaced by [labelColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoRadioStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    WidgetStateProperty<Color?>? labelColor,
    double? borderWidth,
    double? size,
    double? dotSize,
    double? gap,
    TextStyle? textStyle,
  }) {
    return NeoRadioStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      labelColor: labelColor ?? this.labelColor,
      borderWidth: borderWidth ?? this.borderWidth,
      size: size ?? this.size,
      dotSize: dotSize ?? this.dotSize,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoRadioStyle merge(NeoRadioStyle? other) {
    if (other == null) return this;
    return NeoRadioStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      labelColor: labelColor ?? other.labelColor,
      borderWidth: borderWidth ?? other.borderWidth,
      size: size ?? other.size,
      dotSize: dotSize ?? other.dotSize,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoRadioStyle? lerp(NeoRadioStyle? a, NeoRadioStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoRadioStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      labelColor: states(a.labelColor, b.labelColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      size: both(a.size, b.size, lerpDouble),
      dotSize: both(a.dotSize, b.dotSize, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoRadioStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.labelColor == labelColor &&
        other.borderWidth == borderWidth &&
        other.size == size &&
        other.dotSize == dotSize &&
        other.gap == gap &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    foregroundColor,
    borderColor,
    shadowColor,
    shadowOffset,
    labelColor,
    borderWidth,
    size,
    dotSize,
    gap,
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
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'labelColor',
          labelColor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(DoubleProperty('dotSize', dotSize, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

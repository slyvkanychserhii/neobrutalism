import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoCheckbox`.
///
/// Every property is optional. A checkbox resolves each one, for its current
/// [WidgetState]s ([WidgetState.selected] while on, hovered, pressed,
/// disabled...), from the first source that gives a non-null value: the
/// `style` passed to it, `NeoThemeData.checkbox`, then the built-in
/// defaults derived from `NeoColors` and `NeoMetrics`.
@immutable
class NeoCheckboxStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoCheckboxStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.labelColor,
    this.borderWidth,
    this.radius,
    this.size,
    this.gap,
    this.textStyle,
  });

  /// Fill of the box.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the check mark and the dash.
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

  /// Corner radius of the box.
  final double? radius;

  /// Width and height of the box, border included.
  final double? size;

  /// Space between the box and the label.
  final double? gap;

  /// Style of the label; its color is replaced by [labelColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoCheckboxStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    WidgetStateProperty<Color?>? labelColor,
    double? borderWidth,
    double? radius,
    double? size,
    double? gap,
    TextStyle? textStyle,
  }) {
    return NeoCheckboxStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      labelColor: labelColor ?? this.labelColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      size: size ?? this.size,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoCheckboxStyle merge(NeoCheckboxStyle? other) {
    if (other == null) return this;
    return NeoCheckboxStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      labelColor: labelColor ?? other.labelColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      size: size ?? other.size,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoCheckboxStyle? lerp(
    NeoCheckboxStyle? a,
    NeoCheckboxStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoCheckboxStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      labelColor: states(a.labelColor, b.labelColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      size: both(a.size, b.size, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoCheckboxStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.labelColor == labelColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.size == size &&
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
    radius,
    size,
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
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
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

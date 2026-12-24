import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoStepper`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.stepper`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`. The colors resolve
/// with [WidgetState.disabled] when it cannot change.
@immutable
class NeoStepperStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoStepperStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.padding,
    this.compactPadding,
    this.labelColor,
    this.labelStyle,
    this.valueColor,
    this.valueStyle,
    this.compactValueStyle,
    this.compactValueWidth,
    this.gap,
  });

  /// Fill of the box.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the box's border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Width of the box's border.
  final double? borderWidth;

  /// Corner radius of the box.
  final double? radius;

  /// Space inside the box, around the label, the value and the
  /// buttons.
  final EdgeInsetsGeometry? padding;

  /// Space inside the box of a compact stepper.
  final EdgeInsetsGeometry? compactPadding;

  /// Color of the label over the value.
  final WidgetStateProperty<Color?>? labelColor;

  /// Style of the label over the value.
  final TextStyle? labelStyle;

  /// Color of the value.
  final WidgetStateProperty<Color?>? valueColor;

  /// Style of the value.
  final TextStyle? valueStyle;

  /// Style of the value of a compact stepper.
  final TextStyle? compactValueStyle;

  /// Least width of the value of a compact stepper, so that its
  /// buttons do not move as it changes.
  final double? compactValueWidth;

  /// Space between the value and the buttons, and between the
  /// buttons.
  final double? gap;

  /// Returns a copy with the given properties replaced.
  NeoStepperStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? borderColor,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? compactPadding,
    WidgetStateProperty<Color?>? labelColor,
    TextStyle? labelStyle,
    WidgetStateProperty<Color?>? valueColor,
    TextStyle? valueStyle,
    TextStyle? compactValueStyle,
    double? compactValueWidth,
    double? gap,
  }) {
    return NeoStepperStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      compactPadding: compactPadding ?? this.compactPadding,
      labelColor: labelColor ?? this.labelColor,
      labelStyle: labelStyle ?? this.labelStyle,
      valueColor: valueColor ?? this.valueColor,
      valueStyle: valueStyle ?? this.valueStyle,
      compactValueStyle: compactValueStyle ?? this.compactValueStyle,
      compactValueWidth: compactValueWidth ?? this.compactValueWidth,
      gap: gap ?? this.gap,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoStepperStyle merge(NeoStepperStyle? other) {
    if (other == null) return this;
    return NeoStepperStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      compactPadding: compactPadding ?? other.compactPadding,
      labelColor: labelColor ?? other.labelColor,
      labelStyle: labelStyle ?? other.labelStyle,
      valueColor: valueColor ?? other.valueColor,
      valueStyle: valueStyle ?? other.valueStyle,
      compactValueStyle: compactValueStyle ?? other.compactValueStyle,
      compactValueWidth: compactValueWidth ?? other.compactValueWidth,
      gap: gap ?? other.gap,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoStepperStyle? lerp(
    NeoStepperStyle? a,
    NeoStepperStyle? b,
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
    return NeoStepperStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      compactPadding: both(
        a.compactPadding,
        b.compactPadding,
        EdgeInsetsGeometry.lerp,
      ),
      labelColor: states(a.labelColor, b.labelColor, Color.lerp),
      labelStyle: both(a.labelStyle, b.labelStyle, TextStyle.lerp),
      valueColor: states(a.valueColor, b.valueColor, Color.lerp),
      valueStyle: both(a.valueStyle, b.valueStyle, TextStyle.lerp),
      compactValueStyle: both(
        a.compactValueStyle,
        b.compactValueStyle,
        TextStyle.lerp,
      ),
      compactValueWidth: both(
        a.compactValueWidth,
        b.compactValueWidth,
        lerpDouble,
      ),
      gap: both(a.gap, b.gap, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoStepperStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.compactPadding == compactPadding &&
        other.labelColor == labelColor &&
        other.labelStyle == labelStyle &&
        other.valueColor == valueColor &&
        other.valueStyle == valueStyle &&
        other.compactValueStyle == compactValueStyle &&
        other.compactValueWidth == compactValueWidth &&
        other.gap == gap;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    borderWidth,
    radius,
    padding,
    compactPadding,
    labelColor,
    labelStyle,
    valueColor,
    valueStyle,
    compactValueStyle,
    compactValueWidth,
    gap,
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
          'borderColor',
          borderColor,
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
          'compactPadding',
          compactPadding,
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
      ..add(
        DiagnosticsProperty<TextStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'valueColor',
          valueColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'valueStyle',
          valueStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'compactValueStyle',
          compactValueStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty(
          'compactValueWidth',
          compactValueWidth,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: null));
  }
}

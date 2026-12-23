import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoTextField`.
///
/// Every property is optional. A text field resolves each one, for its
/// current [WidgetState]s (hovered, focused, disabled, error), from the
/// first source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.textField`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`.
@immutable
class NeoTextFieldStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoTextFieldStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.hintColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.iconColor,
    this.labelColor,
    this.helperColor,
    this.cursorColor,
    this.selectionColor,
    this.handleColor,
    this.borderWidth,
    this.radius,
    this.padding,
    this.minHeight,
    this.gap,
    this.iconSize,
    this.textStyle,
    this.labelStyle,
    this.helperStyle,
  });

  /// Fill of the box.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the text.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the hint shown while the field is empty.
  final WidgetStateProperty<Color?>? hintColor;

  /// Color of the border.
  final WidgetStateProperty<Color?>? borderColor;

  /// Color of the hard shadow.
  final WidgetStateProperty<Color?>? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final WidgetStateProperty<Offset?>? shadowOffset;

  /// Color of the prefix, the suffix and the clear button.
  final WidgetStateProperty<Color?>? iconColor;

  /// Color of the label above the box.
  final WidgetStateProperty<Color?>? labelColor;

  /// Color of the helper or error text and the counter below the box.
  final WidgetStateProperty<Color?>? helperColor;

  /// Color of the cursor.
  final Color? cursorColor;

  /// Color behind selected text.
  final Color? selectionColor;

  /// Fill of the selection handles on touch screens.
  final Color? handleColor;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius of the box.
  final double? radius;

  /// Space between the border and the text.
  final EdgeInsetsGeometry? padding;

  /// Minimum height of the box, border included.
  final double? minHeight;

  /// Space between the label, the box and the text below it.
  final double? gap;

  /// Size of the prefix, the suffix and the clear mark.
  final double? iconSize;

  /// Style of the text; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Style of the label; its color is replaced by [labelColor].
  final TextStyle? labelStyle;

  /// Style of the text below the box; its color is replaced by
  /// [helperColor].
  final TextStyle? helperStyle;

  /// Returns a copy with the given properties replaced.
  NeoTextFieldStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? hintColor,
    WidgetStateProperty<Color?>? borderColor,
    WidgetStateProperty<Color?>? shadowColor,
    WidgetStateProperty<Offset?>? shadowOffset,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<Color?>? labelColor,
    WidgetStateProperty<Color?>? helperColor,
    Color? cursorColor,
    Color? selectionColor,
    Color? handleColor,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    double? minHeight,
    double? gap,
    double? iconSize,
    TextStyle? textStyle,
    TextStyle? labelStyle,
    TextStyle? helperStyle,
  }) {
    return NeoTextFieldStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      hintColor: hintColor ?? this.hintColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      iconColor: iconColor ?? this.iconColor,
      labelColor: labelColor ?? this.labelColor,
      helperColor: helperColor ?? this.helperColor,
      cursorColor: cursorColor ?? this.cursorColor,
      selectionColor: selectionColor ?? this.selectionColor,
      handleColor: handleColor ?? this.handleColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      minHeight: minHeight ?? this.minHeight,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      textStyle: textStyle ?? this.textStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      helperStyle: helperStyle ?? this.helperStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoTextFieldStyle merge(NeoTextFieldStyle? other) {
    if (other == null) return this;
    return NeoTextFieldStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      hintColor: hintColor ?? other.hintColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      iconColor: iconColor ?? other.iconColor,
      labelColor: labelColor ?? other.labelColor,
      helperColor: helperColor ?? other.helperColor,
      cursorColor: cursorColor ?? other.cursorColor,
      selectionColor: selectionColor ?? other.selectionColor,
      handleColor: handleColor ?? other.handleColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      minHeight: minHeight ?? other.minHeight,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: textStyle ?? other.textStyle,
      labelStyle: labelStyle ?? other.labelStyle,
      helperStyle: helperStyle ?? other.helperStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoTextFieldStyle? lerp(
    NeoTextFieldStyle? a,
    NeoTextFieldStyle? b,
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
    return NeoTextFieldStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      hintColor: states(a.hintColor, b.hintColor, Color.lerp),
      borderColor: states(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: states(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: states(a.shadowOffset, b.shadowOffset, Offset.lerp),
      iconColor: states(a.iconColor, b.iconColor, Color.lerp),
      labelColor: states(a.labelColor, b.labelColor, Color.lerp),
      helperColor: states(a.helperColor, b.helperColor, Color.lerp),
      cursorColor: both(a.cursorColor, b.cursorColor, Color.lerp),
      selectionColor: both(a.selectionColor, b.selectionColor, Color.lerp),
      handleColor: both(a.handleColor, b.handleColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      minHeight: both(a.minHeight, b.minHeight, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      labelStyle: both(a.labelStyle, b.labelStyle, TextStyle.lerp),
      helperStyle: both(a.helperStyle, b.helperStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTextFieldStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.hintColor == hintColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.iconColor == iconColor &&
        other.labelColor == labelColor &&
        other.helperColor == helperColor &&
        other.cursorColor == cursorColor &&
        other.selectionColor == selectionColor &&
        other.handleColor == handleColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.minHeight == minHeight &&
        other.gap == gap &&
        other.iconSize == iconSize &&
        other.textStyle == textStyle &&
        other.labelStyle == labelStyle &&
        other.helperStyle == helperStyle;
  }

  @override
  int get hashCode => Object.hashAll([
    backgroundColor,
    foregroundColor,
    hintColor,
    borderColor,
    shadowColor,
    shadowOffset,
    iconColor,
    labelColor,
    helperColor,
    cursorColor,
    selectionColor,
    handleColor,
    borderWidth,
    radius,
    padding,
    minHeight,
    gap,
    iconSize,
    textStyle,
    labelStyle,
    helperStyle,
  ]);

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
          'hintColor',
          hintColor,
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
          'iconColor',
          iconColor,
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
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'helperColor',
          helperColor,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('cursorColor', cursorColor, defaultValue: null))
      ..add(ColorProperty('selectionColor', selectionColor, defaultValue: null))
      ..add(ColorProperty('handleColor', handleColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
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
        DiagnosticsProperty<TextStyle>(
          'helperStyle',
          helperStyle,
          defaultValue: null,
        ),
      );
  }
}

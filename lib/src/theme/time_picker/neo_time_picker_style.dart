import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of the wheels of `NeoTimeField`, `NeoDurationField`,
/// `showNeoTimePicker` and `showNeoDurationPicker`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.timePicker`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoTimePickerStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoTimePickerStyle({
    this.textColor,
    this.selectedTextColor,
    this.textStyle,
    this.selectionColor,
    this.selectionBorderColor,
    this.selectionBorderWidth,
    this.focusColor,
    this.labelColor,
    this.labelStyle,
    this.itemExtent,
    this.labelGap,
    this.wheelGap,
  });

  /// Color of the numbers above and below the selection.
  final Color? textColor;

  /// Color of the number in the selection.
  final Color? selectedTextColor;

  /// Style of the numbers; its color is replaced by [textColor] or
  /// [selectedTextColor].
  final TextStyle? textStyle;

  /// Fill of the selection, the frame across the wheel's middle.
  final Color? selectionColor;

  /// Color of the selection's border.
  final Color? selectionBorderColor;

  /// Width of the selection's border.
  final double? selectionBorderWidth;

  /// Color of the focus ring around a focused wheel's selection.
  final Color? focusColor;

  /// Color of the caption above each wheel.
  final Color? labelColor;

  /// Style of the caption above each wheel.
  final TextStyle? labelStyle;

  /// Height of one number; the wheel shows three.
  final double? itemExtent;

  /// Space between a caption and its wheel.
  final double? labelGap;

  /// Space between the wheels.
  final double? wheelGap;

  /// Returns a copy with the given properties replaced.
  NeoTimePickerStyle copyWith({
    Color? textColor,
    Color? selectedTextColor,
    TextStyle? textStyle,
    Color? selectionColor,
    Color? selectionBorderColor,
    double? selectionBorderWidth,
    Color? focusColor,
    Color? labelColor,
    TextStyle? labelStyle,
    double? itemExtent,
    double? labelGap,
    double? wheelGap,
  }) {
    return NeoTimePickerStyle(
      textColor: textColor ?? this.textColor,
      selectedTextColor: selectedTextColor ?? this.selectedTextColor,
      textStyle: textStyle ?? this.textStyle,
      selectionColor: selectionColor ?? this.selectionColor,
      selectionBorderColor: selectionBorderColor ?? this.selectionBorderColor,
      selectionBorderWidth: selectionBorderWidth ?? this.selectionBorderWidth,
      focusColor: focusColor ?? this.focusColor,
      labelColor: labelColor ?? this.labelColor,
      labelStyle: labelStyle ?? this.labelStyle,
      itemExtent: itemExtent ?? this.itemExtent,
      labelGap: labelGap ?? this.labelGap,
      wheelGap: wheelGap ?? this.wheelGap,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoTimePickerStyle merge(NeoTimePickerStyle? other) {
    if (other == null) return this;
    return NeoTimePickerStyle(
      textColor: textColor ?? other.textColor,
      selectedTextColor: selectedTextColor ?? other.selectedTextColor,
      textStyle: textStyle ?? other.textStyle,
      selectionColor: selectionColor ?? other.selectionColor,
      selectionBorderColor: selectionBorderColor ?? other.selectionBorderColor,
      selectionBorderWidth: selectionBorderWidth ?? other.selectionBorderWidth,
      focusColor: focusColor ?? other.focusColor,
      labelColor: labelColor ?? other.labelColor,
      labelStyle: labelStyle ?? other.labelStyle,
      itemExtent: itemExtent ?? other.itemExtent,
      labelGap: labelGap ?? other.labelGap,
      wheelGap: wheelGap ?? other.wheelGap,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoTimePickerStyle? lerp(
    NeoTimePickerStyle? a,
    NeoTimePickerStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoTimePickerStyle(
      textColor: both(a.textColor, b.textColor, Color.lerp),
      selectedTextColor: both(
        a.selectedTextColor,
        b.selectedTextColor,
        Color.lerp,
      ),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      selectionColor: both(a.selectionColor, b.selectionColor, Color.lerp),
      selectionBorderColor: both(
        a.selectionBorderColor,
        b.selectionBorderColor,
        Color.lerp,
      ),
      selectionBorderWidth: both(
        a.selectionBorderWidth,
        b.selectionBorderWidth,
        lerpDouble,
      ),
      focusColor: both(a.focusColor, b.focusColor, Color.lerp),
      labelColor: both(a.labelColor, b.labelColor, Color.lerp),
      labelStyle: both(a.labelStyle, b.labelStyle, TextStyle.lerp),
      itemExtent: both(a.itemExtent, b.itemExtent, lerpDouble),
      labelGap: both(a.labelGap, b.labelGap, lerpDouble),
      wheelGap: both(a.wheelGap, b.wheelGap, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTimePickerStyle &&
        other.textColor == textColor &&
        other.selectedTextColor == selectedTextColor &&
        other.textStyle == textStyle &&
        other.selectionColor == selectionColor &&
        other.selectionBorderColor == selectionBorderColor &&
        other.selectionBorderWidth == selectionBorderWidth &&
        other.focusColor == focusColor &&
        other.labelColor == labelColor &&
        other.labelStyle == labelStyle &&
        other.itemExtent == itemExtent &&
        other.labelGap == labelGap &&
        other.wheelGap == wheelGap;
  }

  @override
  int get hashCode => Object.hash(
    textColor,
    selectedTextColor,
    textStyle,
    selectionColor,
    selectionBorderColor,
    selectionBorderWidth,
    focusColor,
    labelColor,
    labelStyle,
    itemExtent,
    labelGap,
    wheelGap,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('textColor', textColor, defaultValue: null))
      ..add(
        ColorProperty(
          'selectedTextColor',
          selectedTextColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('selectionColor', selectionColor, defaultValue: null))
      ..add(
        ColorProperty(
          'selectionBorderColor',
          selectionBorderColor,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty(
          'selectionBorderWidth',
          selectionBorderWidth,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null))
      ..add(ColorProperty('labelColor', labelColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('itemExtent', itemExtent, defaultValue: null))
      ..add(DoubleProperty('labelGap', labelGap, defaultValue: null))
      ..add(DoubleProperty('wheelGap', wheelGap, defaultValue: null));
  }
}

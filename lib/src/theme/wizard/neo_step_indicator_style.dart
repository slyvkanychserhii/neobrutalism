import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoStepIndicator`, and of the one at the top of
/// `NeoWizard`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.stepIndicator`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoStepIndicatorStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoStepIndicatorStyle({
    this.markerSize,
    this.doneColor,
    this.onDoneColor,
    this.currentColor,
    this.onCurrentColor,
    this.upcomingColor,
    this.onUpcomingColor,
    this.upcomingBorderColor,
    this.borderColor,
    this.borderWidth,
    this.shadowColor,
    this.shadowOffset,
    this.lineColor,
    this.doneLineColor,
    this.lineWidth,
    this.numberStyle,
    this.titleColor,
    this.upcomingTitleColor,
    this.titleStyle,
    this.titleGap,
    this.focusColor,
  });

  /// Side of a step's square marker.
  final double? markerSize;

  /// Fill of a done step's marker; hovered, focused or pressed.
  final WidgetStateProperty<Color?>? doneColor;

  /// Color of the check on a done step's marker.
  final Color? onDoneColor;

  /// Fill of the current step's marker.
  final Color? currentColor;

  /// Color of the current step's number.
  final Color? onCurrentColor;

  /// Fill of an upcoming step's marker.
  final Color? upcomingColor;

  /// Color of an upcoming step's number.
  final Color? onUpcomingColor;

  /// Color of an upcoming step's marker's border.
  final Color? upcomingBorderColor;

  /// Color of the done and current markers' border.
  final Color? borderColor;

  /// Width of the markers' borders.
  final double? borderWidth;

  /// Color of the current marker's shadow.
  final Color? shadowColor;

  /// Offset of the current marker's shadow.
  final Offset? shadowOffset;

  /// Color of the line ahead of a step not done.
  final Color? lineColor;

  /// Color of the line from a done step to the next.
  final Color? doneLineColor;

  /// Width of the line between the markers.
  final double? lineWidth;

  /// Style of the steps' numbers.
  final TextStyle? numberStyle;

  /// Color of a done or current step's title.
  final Color? titleColor;

  /// Color of an upcoming step's title.
  final Color? upcomingTitleColor;

  /// Style of the steps' titles.
  final TextStyle? titleStyle;

  /// Space between a marker and its title.
  final double? titleGap;

  /// Color of the focus ring around a focused marker.
  final Color? focusColor;

  /// Returns a copy with the given properties replaced.
  NeoStepIndicatorStyle copyWith({
    double? markerSize,
    WidgetStateProperty<Color?>? doneColor,
    Color? onDoneColor,
    Color? currentColor,
    Color? onCurrentColor,
    Color? upcomingColor,
    Color? onUpcomingColor,
    Color? upcomingBorderColor,
    Color? borderColor,
    double? borderWidth,
    Color? shadowColor,
    Offset? shadowOffset,
    Color? lineColor,
    Color? doneLineColor,
    double? lineWidth,
    TextStyle? numberStyle,
    Color? titleColor,
    Color? upcomingTitleColor,
    TextStyle? titleStyle,
    double? titleGap,
    Color? focusColor,
  }) {
    return NeoStepIndicatorStyle(
      markerSize: markerSize ?? this.markerSize,
      doneColor: doneColor ?? this.doneColor,
      onDoneColor: onDoneColor ?? this.onDoneColor,
      currentColor: currentColor ?? this.currentColor,
      onCurrentColor: onCurrentColor ?? this.onCurrentColor,
      upcomingColor: upcomingColor ?? this.upcomingColor,
      onUpcomingColor: onUpcomingColor ?? this.onUpcomingColor,
      upcomingBorderColor: upcomingBorderColor ?? this.upcomingBorderColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      lineColor: lineColor ?? this.lineColor,
      doneLineColor: doneLineColor ?? this.doneLineColor,
      lineWidth: lineWidth ?? this.lineWidth,
      numberStyle: numberStyle ?? this.numberStyle,
      titleColor: titleColor ?? this.titleColor,
      upcomingTitleColor: upcomingTitleColor ?? this.upcomingTitleColor,
      titleStyle: titleStyle ?? this.titleStyle,
      titleGap: titleGap ?? this.titleGap,
      focusColor: focusColor ?? this.focusColor,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoStepIndicatorStyle merge(NeoStepIndicatorStyle? other) {
    if (other == null) return this;
    return NeoStepIndicatorStyle(
      markerSize: markerSize ?? other.markerSize,
      doneColor: doneColor ?? other.doneColor,
      onDoneColor: onDoneColor ?? other.onDoneColor,
      currentColor: currentColor ?? other.currentColor,
      onCurrentColor: onCurrentColor ?? other.onCurrentColor,
      upcomingColor: upcomingColor ?? other.upcomingColor,
      onUpcomingColor: onUpcomingColor ?? other.onUpcomingColor,
      upcomingBorderColor: upcomingBorderColor ?? other.upcomingBorderColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      lineColor: lineColor ?? other.lineColor,
      doneLineColor: doneLineColor ?? other.doneLineColor,
      lineWidth: lineWidth ?? other.lineWidth,
      numberStyle: numberStyle ?? other.numberStyle,
      titleColor: titleColor ?? other.titleColor,
      upcomingTitleColor: upcomingTitleColor ?? other.upcomingTitleColor,
      titleStyle: titleStyle ?? other.titleStyle,
      titleGap: titleGap ?? other.titleGap,
      focusColor: focusColor ?? other.focusColor,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoStepIndicatorStyle? lerp(
    NeoStepIndicatorStyle? a,
    NeoStepIndicatorStyle? b,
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
    return NeoStepIndicatorStyle(
      markerSize: both(a.markerSize, b.markerSize, lerpDouble),
      doneColor: states(a.doneColor, b.doneColor, Color.lerp),
      onDoneColor: both(a.onDoneColor, b.onDoneColor, Color.lerp),
      currentColor: both(a.currentColor, b.currentColor, Color.lerp),
      onCurrentColor: both(a.onCurrentColor, b.onCurrentColor, Color.lerp),
      upcomingColor: both(a.upcomingColor, b.upcomingColor, Color.lerp),
      onUpcomingColor: both(a.onUpcomingColor, b.onUpcomingColor, Color.lerp),
      upcomingBorderColor: both(
        a.upcomingBorderColor,
        b.upcomingBorderColor,
        Color.lerp,
      ),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      lineColor: both(a.lineColor, b.lineColor, Color.lerp),
      doneLineColor: both(a.doneLineColor, b.doneLineColor, Color.lerp),
      lineWidth: both(a.lineWidth, b.lineWidth, lerpDouble),
      numberStyle: both(a.numberStyle, b.numberStyle, TextStyle.lerp),
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      upcomingTitleColor: both(
        a.upcomingTitleColor,
        b.upcomingTitleColor,
        Color.lerp,
      ),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      titleGap: both(a.titleGap, b.titleGap, lerpDouble),
      focusColor: both(a.focusColor, b.focusColor, Color.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoStepIndicatorStyle &&
        other.markerSize == markerSize &&
        other.doneColor == doneColor &&
        other.onDoneColor == onDoneColor &&
        other.currentColor == currentColor &&
        other.onCurrentColor == onCurrentColor &&
        other.upcomingColor == upcomingColor &&
        other.onUpcomingColor == onUpcomingColor &&
        other.upcomingBorderColor == upcomingBorderColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.lineColor == lineColor &&
        other.doneLineColor == doneLineColor &&
        other.lineWidth == lineWidth &&
        other.numberStyle == numberStyle &&
        other.titleColor == titleColor &&
        other.upcomingTitleColor == upcomingTitleColor &&
        other.titleStyle == titleStyle &&
        other.titleGap == titleGap &&
        other.focusColor == focusColor;
  }

  @override
  int get hashCode => Object.hashAll([
    markerSize,
    doneColor,
    onDoneColor,
    currentColor,
    onCurrentColor,
    upcomingColor,
    onUpcomingColor,
    upcomingBorderColor,
    borderColor,
    borderWidth,
    shadowColor,
    shadowOffset,
    lineColor,
    doneLineColor,
    lineWidth,
    numberStyle,
    titleColor,
    upcomingTitleColor,
    titleStyle,
    titleGap,
    focusColor,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('markerSize', markerSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'doneColor',
          doneColor,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('onDoneColor', onDoneColor, defaultValue: null))
      ..add(ColorProperty('currentColor', currentColor, defaultValue: null))
      ..add(ColorProperty('onCurrentColor', onCurrentColor, defaultValue: null))
      ..add(ColorProperty('upcomingColor', upcomingColor, defaultValue: null))
      ..add(
        ColorProperty('onUpcomingColor', onUpcomingColor, defaultValue: null),
      )
      ..add(
        ColorProperty(
          'upcomingBorderColor',
          upcomingBorderColor,
          defaultValue: null,
        ),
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
      ..add(ColorProperty('lineColor', lineColor, defaultValue: null))
      ..add(ColorProperty('doneLineColor', doneLineColor, defaultValue: null))
      ..add(DoubleProperty('lineWidth', lineWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'numberStyle',
          numberStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        ColorProperty(
          'upcomingTitleColor',
          upcomingTitleColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('titleGap', titleGap, defaultValue: null))
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null));
  }
}

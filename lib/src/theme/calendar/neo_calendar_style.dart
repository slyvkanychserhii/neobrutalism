import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoCalendar`, also in `NeoDateField`'s sheet.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.calendar`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`. A day is
/// [WidgetState.selected] when it is the chosen one.
@immutable
class NeoCalendarStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoCalendarStyle({
    this.dayColor,
    this.dayForegroundColor,
    this.dayBorderColor,
    this.todayBorderColor,
    this.dayBorderWidth,
    this.focusColor,
    this.dayTextStyle,
    this.dayMinHeight,
    this.daySpacing,
    this.weekdayColor,
    this.weekdayStyle,
    this.headerColor,
    this.headerStyle,
    this.gap,
  });

  /// Fill of a day.
  final WidgetStateProperty<Color?>? dayColor;

  /// Color of a day's number.
  final WidgetStateProperty<Color?>? dayForegroundColor;

  /// Color of a day's border.
  final WidgetStateProperty<Color?>? dayBorderColor;

  /// Color of today's border, when it is not chosen.
  final Color? todayBorderColor;

  /// Width of a day's border.
  final double? dayBorderWidth;

  /// Color of the focus ring inside a focused day.
  final Color? focusColor;

  /// Style of the days' numbers; today's and the chosen one's are
  /// bolder.
  final TextStyle? dayTextStyle;

  /// Least height of a day.
  final double? dayMinHeight;

  /// Space between the days, across and down.
  final double? daySpacing;

  /// Color of the weekdays' names.
  final Color? weekdayColor;

  /// Style of the weekdays' names.
  final TextStyle? weekdayStyle;

  /// Color of the month and year.
  final Color? headerColor;

  /// Style of the month and year.
  final TextStyle? headerStyle;

  /// Space between the header, the weekdays and the days.
  final double? gap;

  /// Returns a copy with the given properties replaced.
  NeoCalendarStyle copyWith({
    WidgetStateProperty<Color?>? dayColor,
    WidgetStateProperty<Color?>? dayForegroundColor,
    WidgetStateProperty<Color?>? dayBorderColor,
    Color? todayBorderColor,
    double? dayBorderWidth,
    Color? focusColor,
    TextStyle? dayTextStyle,
    double? dayMinHeight,
    double? daySpacing,
    Color? weekdayColor,
    TextStyle? weekdayStyle,
    Color? headerColor,
    TextStyle? headerStyle,
    double? gap,
  }) {
    return NeoCalendarStyle(
      dayColor: dayColor ?? this.dayColor,
      dayForegroundColor: dayForegroundColor ?? this.dayForegroundColor,
      dayBorderColor: dayBorderColor ?? this.dayBorderColor,
      todayBorderColor: todayBorderColor ?? this.todayBorderColor,
      dayBorderWidth: dayBorderWidth ?? this.dayBorderWidth,
      focusColor: focusColor ?? this.focusColor,
      dayTextStyle: dayTextStyle ?? this.dayTextStyle,
      dayMinHeight: dayMinHeight ?? this.dayMinHeight,
      daySpacing: daySpacing ?? this.daySpacing,
      weekdayColor: weekdayColor ?? this.weekdayColor,
      weekdayStyle: weekdayStyle ?? this.weekdayStyle,
      headerColor: headerColor ?? this.headerColor,
      headerStyle: headerStyle ?? this.headerStyle,
      gap: gap ?? this.gap,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoCalendarStyle merge(NeoCalendarStyle? other) {
    if (other == null) return this;
    return NeoCalendarStyle(
      dayColor: dayColor ?? other.dayColor,
      dayForegroundColor: dayForegroundColor ?? other.dayForegroundColor,
      dayBorderColor: dayBorderColor ?? other.dayBorderColor,
      todayBorderColor: todayBorderColor ?? other.todayBorderColor,
      dayBorderWidth: dayBorderWidth ?? other.dayBorderWidth,
      focusColor: focusColor ?? other.focusColor,
      dayTextStyle: dayTextStyle ?? other.dayTextStyle,
      dayMinHeight: dayMinHeight ?? other.dayMinHeight,
      daySpacing: daySpacing ?? other.daySpacing,
      weekdayColor: weekdayColor ?? other.weekdayColor,
      weekdayStyle: weekdayStyle ?? other.weekdayStyle,
      headerColor: headerColor ?? other.headerColor,
      headerStyle: headerStyle ?? other.headerStyle,
      gap: gap ?? other.gap,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoCalendarStyle? lerp(
    NeoCalendarStyle? a,
    NeoCalendarStyle? b,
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
    return NeoCalendarStyle(
      dayColor: states(a.dayColor, b.dayColor, Color.lerp),
      dayForegroundColor: states(
        a.dayForegroundColor,
        b.dayForegroundColor,
        Color.lerp,
      ),
      dayBorderColor: states(a.dayBorderColor, b.dayBorderColor, Color.lerp),
      todayBorderColor: both(
        a.todayBorderColor,
        b.todayBorderColor,
        Color.lerp,
      ),
      dayBorderWidth: both(a.dayBorderWidth, b.dayBorderWidth, lerpDouble),
      focusColor: both(a.focusColor, b.focusColor, Color.lerp),
      dayTextStyle: both(a.dayTextStyle, b.dayTextStyle, TextStyle.lerp),
      dayMinHeight: both(a.dayMinHeight, b.dayMinHeight, lerpDouble),
      daySpacing: both(a.daySpacing, b.daySpacing, lerpDouble),
      weekdayColor: both(a.weekdayColor, b.weekdayColor, Color.lerp),
      weekdayStyle: both(a.weekdayStyle, b.weekdayStyle, TextStyle.lerp),
      headerColor: both(a.headerColor, b.headerColor, Color.lerp),
      headerStyle: both(a.headerStyle, b.headerStyle, TextStyle.lerp),
      gap: both(a.gap, b.gap, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoCalendarStyle &&
        other.dayColor == dayColor &&
        other.dayForegroundColor == dayForegroundColor &&
        other.dayBorderColor == dayBorderColor &&
        other.todayBorderColor == todayBorderColor &&
        other.dayBorderWidth == dayBorderWidth &&
        other.focusColor == focusColor &&
        other.dayTextStyle == dayTextStyle &&
        other.dayMinHeight == dayMinHeight &&
        other.daySpacing == daySpacing &&
        other.weekdayColor == weekdayColor &&
        other.weekdayStyle == weekdayStyle &&
        other.headerColor == headerColor &&
        other.headerStyle == headerStyle &&
        other.gap == gap;
  }

  @override
  int get hashCode => Object.hash(
    dayColor,
    dayForegroundColor,
    dayBorderColor,
    todayBorderColor,
    dayBorderWidth,
    focusColor,
    dayTextStyle,
    dayMinHeight,
    daySpacing,
    weekdayColor,
    weekdayStyle,
    headerColor,
    headerStyle,
    gap,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'dayColor',
          dayColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'dayForegroundColor',
          dayForegroundColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'dayBorderColor',
          dayBorderColor,
          defaultValue: null,
        ),
      )
      ..add(
        ColorProperty('todayBorderColor', todayBorderColor, defaultValue: null),
      )
      ..add(
        DoubleProperty('dayBorderWidth', dayBorderWidth, defaultValue: null),
      )
      ..add(ColorProperty('focusColor', focusColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'dayTextStyle',
          dayTextStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('dayMinHeight', dayMinHeight, defaultValue: null))
      ..add(DoubleProperty('daySpacing', daySpacing, defaultValue: null))
      ..add(ColorProperty('weekdayColor', weekdayColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'weekdayStyle',
          weekdayStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('headerColor', headerColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'headerStyle',
          headerStyle,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: null));
  }
}

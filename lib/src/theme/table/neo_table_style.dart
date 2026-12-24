import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoTable`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.table`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
@immutable
class NeoTableStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoTableStyle({
    this.headerColor,
    this.headerTextColor,
    this.headerTextStyle,
    this.rowColor,
    this.alternateRowColor,
    this.textColor,
    this.textStyle,
    this.firstColumnTextStyle,
    this.borderColor,
    this.borderWidth,
    this.dividerColor,
    this.dividerWidth,
    this.shadowColor,
    this.shadowOffset,
    this.radius,
    this.cellPadding,
    this.minRowHeight,
    this.sortIconSize,
  });

  /// Fill of the header row's cells; hovered or pressed on a sortable column.
  final WidgetStateProperty<Color?>? headerColor;

  /// Color of the header's text and sort arrow.
  /// The focus ring inside a focused one takes this color too.
  final WidgetStateProperty<Color?>? headerTextColor;

  /// Style of the header's text, in capitals.
  final TextStyle? headerTextStyle;

  /// Fill of the rows.
  final Color? rowColor;

  /// Fill of every second row.
  final Color? alternateRowColor;

  /// Color of the cells' text.
  final Color? textColor;

  /// Style of the cells' text.
  final TextStyle? textStyle;

  /// Style of the first column's text, the rows' names.
  final TextStyle? firstColumnTextStyle;

  /// Color of the border around the table.
  final Color? borderColor;

  /// Width of the border around the table.
  final double? borderWidth;

  /// Color of the lines between the cells.
  final Color? dividerColor;

  /// Width of the lines between the cells.
  final double? dividerWidth;

  /// Color of the table's shadow.
  final Color? shadowColor;

  /// Offset of the table's shadow.
  final Offset? shadowOffset;

  /// Corner radius of the table.
  final double? radius;

  /// Space around a cell's content.
  final EdgeInsetsGeometry? cellPadding;

  /// Least height of a row.
  final double? minRowHeight;

  /// Size of the sort arrow.
  final double? sortIconSize;

  /// Returns a copy with the given properties replaced.
  NeoTableStyle copyWith({
    WidgetStateProperty<Color?>? headerColor,
    WidgetStateProperty<Color?>? headerTextColor,
    TextStyle? headerTextStyle,
    Color? rowColor,
    Color? alternateRowColor,
    Color? textColor,
    TextStyle? textStyle,
    TextStyle? firstColumnTextStyle,
    Color? borderColor,
    double? borderWidth,
    Color? dividerColor,
    double? dividerWidth,
    Color? shadowColor,
    Offset? shadowOffset,
    double? radius,
    EdgeInsetsGeometry? cellPadding,
    double? minRowHeight,
    double? sortIconSize,
  }) {
    return NeoTableStyle(
      headerColor: headerColor ?? this.headerColor,
      headerTextColor: headerTextColor ?? this.headerTextColor,
      headerTextStyle: headerTextStyle ?? this.headerTextStyle,
      rowColor: rowColor ?? this.rowColor,
      alternateRowColor: alternateRowColor ?? this.alternateRowColor,
      textColor: textColor ?? this.textColor,
      textStyle: textStyle ?? this.textStyle,
      firstColumnTextStyle: firstColumnTextStyle ?? this.firstColumnTextStyle,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      dividerColor: dividerColor ?? this.dividerColor,
      dividerWidth: dividerWidth ?? this.dividerWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      radius: radius ?? this.radius,
      cellPadding: cellPadding ?? this.cellPadding,
      minRowHeight: minRowHeight ?? this.minRowHeight,
      sortIconSize: sortIconSize ?? this.sortIconSize,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoTableStyle merge(NeoTableStyle? other) {
    if (other == null) return this;
    return NeoTableStyle(
      headerColor: headerColor ?? other.headerColor,
      headerTextColor: headerTextColor ?? other.headerTextColor,
      headerTextStyle: headerTextStyle ?? other.headerTextStyle,
      rowColor: rowColor ?? other.rowColor,
      alternateRowColor: alternateRowColor ?? other.alternateRowColor,
      textColor: textColor ?? other.textColor,
      textStyle: textStyle ?? other.textStyle,
      firstColumnTextStyle: firstColumnTextStyle ?? other.firstColumnTextStyle,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      dividerColor: dividerColor ?? other.dividerColor,
      dividerWidth: dividerWidth ?? other.dividerWidth,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      radius: radius ?? other.radius,
      cellPadding: cellPadding ?? other.cellPadding,
      minRowHeight: minRowHeight ?? other.minRowHeight,
      sortIconSize: sortIconSize ?? other.sortIconSize,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoTableStyle? lerp(NeoTableStyle? a, NeoTableStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoTableStyle(
      headerColor: states(a.headerColor, b.headerColor, Color.lerp),
      headerTextColor: states(a.headerTextColor, b.headerTextColor, Color.lerp),
      headerTextStyle: both(
        a.headerTextStyle,
        b.headerTextStyle,
        TextStyle.lerp,
      ),
      rowColor: both(a.rowColor, b.rowColor, Color.lerp),
      alternateRowColor: both(
        a.alternateRowColor,
        b.alternateRowColor,
        Color.lerp,
      ),
      textColor: both(a.textColor, b.textColor, Color.lerp),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      firstColumnTextStyle: both(
        a.firstColumnTextStyle,
        b.firstColumnTextStyle,
        TextStyle.lerp,
      ),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      dividerColor: both(a.dividerColor, b.dividerColor, Color.lerp),
      dividerWidth: both(a.dividerWidth, b.dividerWidth, lerpDouble),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      radius: both(a.radius, b.radius, lerpDouble),
      cellPadding: both(a.cellPadding, b.cellPadding, EdgeInsetsGeometry.lerp),
      minRowHeight: both(a.minRowHeight, b.minRowHeight, lerpDouble),
      sortIconSize: both(a.sortIconSize, b.sortIconSize, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTableStyle &&
        other.headerColor == headerColor &&
        other.headerTextColor == headerTextColor &&
        other.headerTextStyle == headerTextStyle &&
        other.rowColor == rowColor &&
        other.alternateRowColor == alternateRowColor &&
        other.textColor == textColor &&
        other.textStyle == textStyle &&
        other.firstColumnTextStyle == firstColumnTextStyle &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.dividerColor == dividerColor &&
        other.dividerWidth == dividerWidth &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.radius == radius &&
        other.cellPadding == cellPadding &&
        other.minRowHeight == minRowHeight &&
        other.sortIconSize == sortIconSize;
  }

  @override
  int get hashCode => Object.hash(
    headerColor,
    headerTextColor,
    headerTextStyle,
    rowColor,
    alternateRowColor,
    textColor,
    textStyle,
    firstColumnTextStyle,
    borderColor,
    borderWidth,
    dividerColor,
    dividerWidth,
    shadowColor,
    shadowOffset,
    radius,
    cellPadding,
    minRowHeight,
    sortIconSize,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'headerColor',
          headerColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'headerTextColor',
          headerTextColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'headerTextStyle',
          headerTextStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('rowColor', rowColor, defaultValue: null))
      ..add(
        ColorProperty(
          'alternateRowColor',
          alternateRowColor,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('textColor', textColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'firstColumnTextStyle',
          firstColumnTextStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(ColorProperty('dividerColor', dividerColor, defaultValue: null))
      ..add(DoubleProperty('dividerWidth', dividerWidth, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'cellPadding',
          cellPadding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('minRowHeight', minRowHeight, defaultValue: null))
      ..add(DoubleProperty('sortIconSize', sortIconSize, defaultValue: null));
  }
}

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoListTile`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.listTile`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
/// The colors are resolved for the tile's [WidgetState]s (hovered,
/// pressed, focused, disabled...).
@immutable
class NeoListTileStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoListTileStyle({
    this.backgroundColor,
    this.titleColor,
    this.subtitleColor,
    this.iconColor,
    this.valueColor,
    this.focusColor,
    this.padding,
    this.minHeight,
    this.gap,
    this.iconSize,
    this.titleStyle,
    this.subtitleStyle,
    this.valueStyle,
  });

  /// Fill of the tile.
  final WidgetStateProperty<Color?>? backgroundColor;

  /// Color of the title and the chevron.
  final WidgetStateProperty<Color?>? titleColor;

  /// Color of the subtitle.
  final WidgetStateProperty<Color?>? subtitleColor;

  /// Color of the leading icon.
  final WidgetStateProperty<Color?>? iconColor;

  /// Color of the value at the end.
  final WidgetStateProperty<Color?>? valueColor;

  /// Color of the keyboard focus ring inside the tile.
  final WidgetStateProperty<Color?>? focusColor;

  /// Space around the tile's content.
  final EdgeInsetsGeometry? padding;

  /// Least height of the tile.
  final double? minHeight;

  /// Space between the leading widget, the texts and the end.
  final double? gap;

  /// Size of the leading icon and the chevron.
  final double? iconSize;

  /// Style of the title; its color is replaced by [titleColor].
  final TextStyle? titleStyle;

  /// Style of the subtitle; its color is replaced by
  /// [subtitleColor].
  final TextStyle? subtitleStyle;

  /// Style of the value; its color is replaced by [valueColor].
  final TextStyle? valueStyle;

  /// Returns a copy with the given properties replaced.
  NeoListTileStyle copyWith({
    WidgetStateProperty<Color?>? backgroundColor,
    WidgetStateProperty<Color?>? titleColor,
    WidgetStateProperty<Color?>? subtitleColor,
    WidgetStateProperty<Color?>? iconColor,
    WidgetStateProperty<Color?>? valueColor,
    WidgetStateProperty<Color?>? focusColor,
    EdgeInsetsGeometry? padding,
    double? minHeight,
    double? gap,
    double? iconSize,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    TextStyle? valueStyle,
  }) {
    return NeoListTileStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      titleColor: titleColor ?? this.titleColor,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      iconColor: iconColor ?? this.iconColor,
      valueColor: valueColor ?? this.valueColor,
      focusColor: focusColor ?? this.focusColor,
      padding: padding ?? this.padding,
      minHeight: minHeight ?? this.minHeight,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      valueStyle: valueStyle ?? this.valueStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoListTileStyle merge(NeoListTileStyle? other) {
    if (other == null) return this;
    return NeoListTileStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      titleColor: titleColor ?? other.titleColor,
      subtitleColor: subtitleColor ?? other.subtitleColor,
      iconColor: iconColor ?? other.iconColor,
      valueColor: valueColor ?? other.valueColor,
      focusColor: focusColor ?? other.focusColor,
      padding: padding ?? other.padding,
      minHeight: minHeight ?? other.minHeight,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      titleStyle: titleStyle ?? other.titleStyle,
      subtitleStyle: subtitleStyle ?? other.subtitleStyle,
      valueStyle: valueStyle ?? other.valueStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoListTileStyle? lerp(
    NeoListTileStyle? a,
    NeoListTileStyle? b,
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
    return NeoListTileStyle(
      backgroundColor: states(a.backgroundColor, b.backgroundColor, Color.lerp),
      titleColor: states(a.titleColor, b.titleColor, Color.lerp),
      subtitleColor: states(a.subtitleColor, b.subtitleColor, Color.lerp),
      iconColor: states(a.iconColor, b.iconColor, Color.lerp),
      valueColor: states(a.valueColor, b.valueColor, Color.lerp),
      focusColor: states(a.focusColor, b.focusColor, Color.lerp),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      minHeight: both(a.minHeight, b.minHeight, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      subtitleStyle: both(a.subtitleStyle, b.subtitleStyle, TextStyle.lerp),
      valueStyle: both(a.valueStyle, b.valueStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoListTileStyle &&
        other.backgroundColor == backgroundColor &&
        other.titleColor == titleColor &&
        other.subtitleColor == subtitleColor &&
        other.iconColor == iconColor &&
        other.valueColor == valueColor &&
        other.focusColor == focusColor &&
        other.padding == padding &&
        other.minHeight == minHeight &&
        other.gap == gap &&
        other.iconSize == iconSize &&
        other.titleStyle == titleStyle &&
        other.subtitleStyle == subtitleStyle &&
        other.valueStyle == valueStyle;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    titleColor,
    subtitleColor,
    iconColor,
    valueColor,
    focusColor,
    padding,
    minHeight,
    gap,
    iconSize,
    titleStyle,
    subtitleStyle,
    valueStyle,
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
          'titleColor',
          titleColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'subtitleColor',
          subtitleColor,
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
          'valueColor',
          valueColor,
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
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'subtitleStyle',
          subtitleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'valueStyle',
          valueStyle,
          defaultValue: null,
        ),
      );
  }
}

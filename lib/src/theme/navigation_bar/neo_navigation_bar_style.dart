import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoNavigationBar`.
///
/// Every property is optional. The bar resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.navigationBar`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`. The colors of a destination are resolved
/// for its own [WidgetState]s ([WidgetState.selected] when it is the
/// current one, hovered, pressed, disabled...).
@immutable
class NeoNavigationBarStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoNavigationBarStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.itemColor,
    this.itemBorderColor,
    this.foregroundColor,
    this.focusColor,
    this.itemBorderWidth,
    this.radius,
    this.padding,
    this.itemSpacing,
    this.itemPadding,
    this.itemMinHeight,
    this.iconSize,
    this.gap,
    this.badgeInset,
    this.textStyle,
    this.uppercase,
  });

  /// Fill of the bar, under the system's bottom inset too.
  final Color? backgroundColor;

  /// Color of the border along the top of the bar.
  final Color? borderColor;

  /// Width of the border along the top of the bar; 0 for none.
  final double? borderWidth;

  /// Fill of a destination.
  final WidgetStateProperty<Color?>? itemColor;

  /// Color of the border of a destination.
  final WidgetStateProperty<Color?>? itemBorderColor;

  /// Color of the icon and label of a destination.
  final WidgetStateProperty<Color?>? foregroundColor;

  /// Color of the keyboard focus ring inside a destination.
  final WidgetStateProperty<Color?>? focusColor;

  /// Width of the border of a destination.
  final double? itemBorderWidth;

  /// Corner radius of a destination.
  final double? radius;

  /// Space between the bar's edges and the destinations.
  final EdgeInsetsGeometry? padding;

  /// Space between two destinations.
  final double? itemSpacing;

  /// Space around the content of a destination, inside its border.
  final EdgeInsetsGeometry? itemPadding;

  /// Least height of a destination, its border included.
  final double? itemMinHeight;

  /// Size of the icons.
  final double? iconSize;

  /// Space between the icon and the label.
  final double? gap;

  /// Space between a badge and the top and end sides of its
  /// destination, inside the border.
  final double? badgeInset;

  /// Style of the labels; its color is replaced by
  /// [foregroundColor].
  final TextStyle? textStyle;

  /// Whether the labels are shown in capitals.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoNavigationBarStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    double? borderWidth,
    WidgetStateProperty<Color?>? itemColor,
    WidgetStateProperty<Color?>? itemBorderColor,
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<Color?>? focusColor,
    double? itemBorderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    double? itemSpacing,
    EdgeInsetsGeometry? itemPadding,
    double? itemMinHeight,
    double? iconSize,
    double? gap,
    double? badgeInset,
    TextStyle? textStyle,
    bool? uppercase,
  }) {
    return NeoNavigationBarStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      itemColor: itemColor ?? this.itemColor,
      itemBorderColor: itemBorderColor ?? this.itemBorderColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      focusColor: focusColor ?? this.focusColor,
      itemBorderWidth: itemBorderWidth ?? this.itemBorderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      itemPadding: itemPadding ?? this.itemPadding,
      itemMinHeight: itemMinHeight ?? this.itemMinHeight,
      iconSize: iconSize ?? this.iconSize,
      gap: gap ?? this.gap,
      badgeInset: badgeInset ?? this.badgeInset,
      textStyle: textStyle ?? this.textStyle,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoNavigationBarStyle merge(NeoNavigationBarStyle? other) {
    if (other == null) return this;
    return NeoNavigationBarStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      itemColor: itemColor ?? other.itemColor,
      itemBorderColor: itemBorderColor ?? other.itemBorderColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      focusColor: focusColor ?? other.focusColor,
      itemBorderWidth: itemBorderWidth ?? other.itemBorderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      itemSpacing: itemSpacing ?? other.itemSpacing,
      itemPadding: itemPadding ?? other.itemPadding,
      itemMinHeight: itemMinHeight ?? other.itemMinHeight,
      iconSize: iconSize ?? other.iconSize,
      gap: gap ?? other.gap,
      badgeInset: badgeInset ?? other.badgeInset,
      textStyle: textStyle ?? other.textStyle,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoNavigationBarStyle? lerp(
    NeoNavigationBarStyle? a,
    NeoNavigationBarStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoNavigationBarStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      itemColor: states(a.itemColor, b.itemColor, Color.lerp),
      itemBorderColor: states(a.itemBorderColor, b.itemBorderColor, Color.lerp),
      foregroundColor: states(a.foregroundColor, b.foregroundColor, Color.lerp),
      focusColor: states(a.focusColor, b.focusColor, Color.lerp),
      itemBorderWidth: both(a.itemBorderWidth, b.itemBorderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      itemSpacing: both(a.itemSpacing, b.itemSpacing, lerpDouble),
      itemPadding: both(a.itemPadding, b.itemPadding, EdgeInsetsGeometry.lerp),
      itemMinHeight: both(a.itemMinHeight, b.itemMinHeight, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      badgeInset: both(a.badgeInset, b.badgeInset, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoNavigationBarStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.itemColor == itemColor &&
        other.itemBorderColor == itemBorderColor &&
        other.foregroundColor == foregroundColor &&
        other.focusColor == focusColor &&
        other.itemBorderWidth == itemBorderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.itemSpacing == itemSpacing &&
        other.itemPadding == itemPadding &&
        other.itemMinHeight == itemMinHeight &&
        other.iconSize == iconSize &&
        other.gap == gap &&
        other.badgeInset == badgeInset &&
        other.textStyle == textStyle &&
        other.uppercase == uppercase;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    borderWidth,
    itemColor,
    itemBorderColor,
    foregroundColor,
    focusColor,
    itemBorderWidth,
    radius,
    padding,
    itemSpacing,
    itemPadding,
    itemMinHeight,
    iconSize,
    gap,
    badgeInset,
    textStyle,
    uppercase,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'itemColor',
          itemColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'itemBorderColor',
          itemBorderColor,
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
          'focusColor',
          focusColor,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty('itemBorderWidth', itemBorderWidth, defaultValue: null),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('itemSpacing', itemSpacing, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'itemPadding',
          itemPadding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('itemMinHeight', itemMinHeight, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('badgeInset', badgeInset, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      );
  }
}

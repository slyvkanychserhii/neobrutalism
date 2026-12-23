import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of a menu: the list a `NeoSelect` opens.
///
/// Every property is optional. A menu resolves each one from the first
/// source that gives a non-null value: the `menuStyle` passed to the
/// widget, `NeoThemeData.menu`, then the built-in defaults derived from
/// `NeoColors` and `NeoMetrics`. Item colors resolve for the item's
/// [WidgetState]s: hovered or focused, selected, disabled.
@immutable
class NeoMenuStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoMenuStyle({
    this.backgroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.itemColor,
    this.itemForegroundColor,
    this.borderWidth,
    this.radius,
    this.itemPadding,
    this.itemMinHeight,
    this.maxHeight,
    this.gap,
    this.iconSize,
    this.textStyle,
  });

  /// Fill of the menu.
  final Color? backgroundColor;

  /// Color of the border.
  final Color? borderColor;

  /// Color of the hard shadow.
  final Color? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final Offset? shadowOffset;

  /// Fill of an item.
  final WidgetStateProperty<Color?>? itemColor;

  /// Color of the text and icons of an item.
  final WidgetStateProperty<Color?>? itemForegroundColor;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space around the content of an item.
  final EdgeInsetsGeometry? itemPadding;

  /// Minimum height of an item.
  final double? itemMinHeight;

  /// Most the menu grows to, border included; it scrolls past that.
  final double? maxHeight;

  /// Space between the field and the menu, and between an item's icon and
  /// text.
  final double? gap;

  /// Size of the icons of the items and of the selected mark.
  final double? iconSize;

  /// Style of the text of the items; its color is replaced by
  /// [itemForegroundColor].
  final TextStyle? textStyle;

  /// Returns a copy with the given properties replaced.
  NeoMenuStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    Color? shadowColor,
    Offset? shadowOffset,
    WidgetStateProperty<Color?>? itemColor,
    WidgetStateProperty<Color?>? itemForegroundColor,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? itemPadding,
    double? itemMinHeight,
    double? maxHeight,
    double? gap,
    double? iconSize,
    TextStyle? textStyle,
  }) {
    return NeoMenuStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      itemColor: itemColor ?? this.itemColor,
      itemForegroundColor: itemForegroundColor ?? this.itemForegroundColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      itemPadding: itemPadding ?? this.itemPadding,
      itemMinHeight: itemMinHeight ?? this.itemMinHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      textStyle: textStyle ?? this.textStyle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoMenuStyle merge(NeoMenuStyle? other) {
    if (other == null) return this;
    return NeoMenuStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      itemColor: itemColor ?? other.itemColor,
      itemForegroundColor: itemForegroundColor ?? other.itemForegroundColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      itemPadding: itemPadding ?? other.itemPadding,
      itemMinHeight: itemMinHeight ?? other.itemMinHeight,
      maxHeight: maxHeight ?? other.maxHeight,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: textStyle ?? other.textStyle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoMenuStyle? lerp(NeoMenuStyle? a, NeoMenuStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    WidgetStateProperty<T?>? states<T extends Object>(
      WidgetStateProperty<T?>? x,
      WidgetStateProperty<T?>? y,
      T? Function(T, T, double) f,
    ) => lerpStates(x, y, t, f);
    return NeoMenuStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      itemColor: states(a.itemColor, b.itemColor, Color.lerp),
      itemForegroundColor: states(
        a.itemForegroundColor,
        b.itemForegroundColor,
        Color.lerp,
      ),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      itemPadding: both(a.itemPadding, b.itemPadding, EdgeInsetsGeometry.lerp),
      itemMinHeight: both(a.itemMinHeight, b.itemMinHeight, lerpDouble),
      maxHeight: both(a.maxHeight, b.maxHeight, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoMenuStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.itemColor == itemColor &&
        other.itemForegroundColor == itemForegroundColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.itemPadding == itemPadding &&
        other.itemMinHeight == itemMinHeight &&
        other.maxHeight == maxHeight &&
        other.gap == gap &&
        other.iconSize == iconSize &&
        other.textStyle == textStyle;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    shadowColor,
    shadowOffset,
    itemColor,
    itemForegroundColor,
    borderWidth,
    radius,
    itemPadding,
    itemMinHeight,
    maxHeight,
    gap,
    iconSize,
    textStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(ColorProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<Offset>(
          'shadowOffset',
          shadowOffset,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'itemColor',
          itemColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStateProperty<Color?>>(
          'itemForegroundColor',
          itemForegroundColor,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'itemPadding',
          itemPadding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('itemMinHeight', itemMinHeight, defaultValue: null))
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

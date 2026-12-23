import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoAccordion`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.accordion`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
/// The header's colors are resolved for its [WidgetState]s
/// ([WidgetState.selected] while the accordion is open, hovered,
/// pressed, focused, disabled...).
@immutable
class NeoAccordionStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoAccordionStyle({
    this.headerColor,
    this.headerForegroundColor,
    this.subtitleColor,
    this.focusColor,
    this.backgroundColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.borderWidth,
    this.radius,
    this.headerPadding,
    this.headerMinHeight,
    this.contentPadding,
    this.gap,
    this.iconSize,
    this.titleStyle,
    this.subtitleStyle,
    this.contentTextStyle,
    this.uppercase,
  });

  /// Fill of the header.
  final WidgetStateProperty<Color?>? headerColor;

  /// Color of the title, the leading icon and the chevron.
  final WidgetStateProperty<Color?>? headerForegroundColor;

  /// Color of the subtitle.
  final WidgetStateProperty<Color?>? subtitleColor;

  /// Color of the keyboard focus ring inside the header.
  final WidgetStateProperty<Color?>? focusColor;

  /// Fill behind the content.
  final Color? backgroundColor;

  /// Color of the border and of the line under the header.
  final Color? borderColor;

  /// Color of the hard shadow.
  final Color? shadowColor;

  /// Offset of the hard shadow; [Offset.zero] for none.
  final Offset? shadowOffset;

  /// Width of the border and of the line under the header.
  final double? borderWidth;

  /// Corner radius of the box.
  final double? radius;

  /// Space around the header's content.
  final EdgeInsetsGeometry? headerPadding;

  /// Least height of the header.
  final double? headerMinHeight;

  /// Space around the content.
  final EdgeInsetsGeometry? contentPadding;

  /// Space between the leading widget, the texts and the chevron.
  final double? gap;

  /// Size of the chevron.
  final double? iconSize;

  /// Style of the title; its color is replaced by
  /// [headerForegroundColor].
  final TextStyle? titleStyle;

  /// Style of the subtitle; its color is replaced by
  /// [subtitleColor].
  final TextStyle? subtitleStyle;

  /// Default text style of the content.
  final TextStyle? contentTextStyle;

  /// Whether the title is shown in capitals.
  final bool? uppercase;

  /// Returns a copy with the given properties replaced.
  NeoAccordionStyle copyWith({
    WidgetStateProperty<Color?>? headerColor,
    WidgetStateProperty<Color?>? headerForegroundColor,
    WidgetStateProperty<Color?>? subtitleColor,
    WidgetStateProperty<Color?>? focusColor,
    Color? backgroundColor,
    Color? borderColor,
    Color? shadowColor,
    Offset? shadowOffset,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? headerPadding,
    double? headerMinHeight,
    EdgeInsetsGeometry? contentPadding,
    double? gap,
    double? iconSize,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    TextStyle? contentTextStyle,
    bool? uppercase,
  }) {
    return NeoAccordionStyle(
      headerColor: headerColor ?? this.headerColor,
      headerForegroundColor:
          headerForegroundColor ?? this.headerForegroundColor,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      focusColor: focusColor ?? this.focusColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      headerPadding: headerPadding ?? this.headerPadding,
      headerMinHeight: headerMinHeight ?? this.headerMinHeight,
      contentPadding: contentPadding ?? this.contentPadding,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      contentTextStyle: contentTextStyle ?? this.contentTextStyle,
      uppercase: uppercase ?? this.uppercase,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoAccordionStyle merge(NeoAccordionStyle? other) {
    if (other == null) return this;
    return NeoAccordionStyle(
      headerColor: headerColor ?? other.headerColor,
      headerForegroundColor:
          headerForegroundColor ?? other.headerForegroundColor,
      subtitleColor: subtitleColor ?? other.subtitleColor,
      focusColor: focusColor ?? other.focusColor,
      backgroundColor: backgroundColor ?? other.backgroundColor,
      borderColor: borderColor ?? other.borderColor,
      shadowColor: shadowColor ?? other.shadowColor,
      shadowOffset: shadowOffset ?? other.shadowOffset,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      headerPadding: headerPadding ?? other.headerPadding,
      headerMinHeight: headerMinHeight ?? other.headerMinHeight,
      contentPadding: contentPadding ?? other.contentPadding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      titleStyle: titleStyle ?? other.titleStyle,
      subtitleStyle: subtitleStyle ?? other.subtitleStyle,
      contentTextStyle: contentTextStyle ?? other.contentTextStyle,
      uppercase: uppercase ?? other.uppercase,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoAccordionStyle? lerp(
    NeoAccordionStyle? a,
    NeoAccordionStyle? b,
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
    return NeoAccordionStyle(
      headerColor: states(a.headerColor, b.headerColor, Color.lerp),
      headerForegroundColor: states(
        a.headerForegroundColor,
        b.headerForegroundColor,
        Color.lerp,
      ),
      subtitleColor: states(a.subtitleColor, b.subtitleColor, Color.lerp),
      focusColor: states(a.focusColor, b.focusColor, Color.lerp),
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      shadowColor: both(a.shadowColor, b.shadowColor, Color.lerp),
      shadowOffset: both(a.shadowOffset, b.shadowOffset, Offset.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      headerPadding: both(
        a.headerPadding,
        b.headerPadding,
        EdgeInsetsGeometry.lerp,
      ),
      headerMinHeight: both(a.headerMinHeight, b.headerMinHeight, lerpDouble),
      contentPadding: both(
        a.contentPadding,
        b.contentPadding,
        EdgeInsetsGeometry.lerp,
      ),
      gap: both(a.gap, b.gap, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      subtitleStyle: both(a.subtitleStyle, b.subtitleStyle, TextStyle.lerp),
      contentTextStyle: both(
        a.contentTextStyle,
        b.contentTextStyle,
        TextStyle.lerp,
      ),
      uppercase: pick(a.uppercase, b.uppercase),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoAccordionStyle &&
        other.headerColor == headerColor &&
        other.headerForegroundColor == headerForegroundColor &&
        other.subtitleColor == subtitleColor &&
        other.focusColor == focusColor &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.shadowColor == shadowColor &&
        other.shadowOffset == shadowOffset &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.headerPadding == headerPadding &&
        other.headerMinHeight == headerMinHeight &&
        other.contentPadding == contentPadding &&
        other.gap == gap &&
        other.iconSize == iconSize &&
        other.titleStyle == titleStyle &&
        other.subtitleStyle == subtitleStyle &&
        other.contentTextStyle == contentTextStyle &&
        other.uppercase == uppercase;
  }

  @override
  int get hashCode => Object.hash(
    headerColor,
    headerForegroundColor,
    subtitleColor,
    focusColor,
    backgroundColor,
    borderColor,
    shadowColor,
    shadowOffset,
    borderWidth,
    radius,
    headerPadding,
    headerMinHeight,
    contentPadding,
    gap,
    iconSize,
    titleStyle,
    subtitleStyle,
    contentTextStyle,
    uppercase,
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
          'headerForegroundColor',
          headerForegroundColor,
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
          'focusColor',
          focusColor,
          defaultValue: null,
        ),
      )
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
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'headerPadding',
          headerPadding,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty('headerMinHeight', headerMinHeight, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'contentPadding',
          contentPadding,
          defaultValue: null,
        ),
      )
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
          'contentTextStyle',
          contentTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      );
  }
}

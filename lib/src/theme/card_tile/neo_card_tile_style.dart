import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoCardTile`.
///
/// Every property is optional. It resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.cardTile`, then the built-in defaults derived from
/// `NeoColors`, `NeoMetrics` and `NeoTypography`.
///
/// The tile's surface, its border, shadow and press, comes from
/// `NeoCardStyle`: see `NeoCardTile.cardStyle`.
@immutable
class NeoCardTileStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoCardTileStyle({
    this.leadingWidth,
    this.leadingColor,
    this.leadingForegroundColor,
    this.leadingTextStyle,
    this.titleColor,
    this.titleStyle,
    this.subtitleColor,
    this.subtitleStyle,
    this.padding,
    this.dividerColor,
    this.dividerWidth,
    this.trailingWidth,
    this.arrowColor,
    this.arrowSize,
  });

  /// Width of the leading block.
  final double? leadingWidth;

  /// Fill of the leading block.
  final Color? leadingColor;

  /// Color of the leading block's text and icon.
  final Color? leadingForegroundColor;

  /// Style of the leading block's text.
  final TextStyle? leadingTextStyle;

  /// Color of the title.
  final Color? titleColor;

  /// Style of the title, in capitals.
  final TextStyle? titleStyle;

  /// Color of the subtitle.
  final Color? subtitleColor;

  /// Style of the subtitle.
  final TextStyle? subtitleStyle;

  /// Space around the title and subtitle.
  final EdgeInsetsGeometry? padding;

  /// Color of the lines that part the blocks.
  final Color? dividerColor;

  /// Width of the lines that part the blocks.
  final double? dividerWidth;

  /// Width of the arrow's block.
  final double? trailingWidth;

  /// Color of the arrow.
  final Color? arrowColor;

  /// Size of the arrow.
  final double? arrowSize;

  /// Returns a copy with the given properties replaced.
  NeoCardTileStyle copyWith({
    double? leadingWidth,
    Color? leadingColor,
    Color? leadingForegroundColor,
    TextStyle? leadingTextStyle,
    Color? titleColor,
    TextStyle? titleStyle,
    Color? subtitleColor,
    TextStyle? subtitleStyle,
    EdgeInsetsGeometry? padding,
    Color? dividerColor,
    double? dividerWidth,
    double? trailingWidth,
    Color? arrowColor,
    double? arrowSize,
  }) {
    return NeoCardTileStyle(
      leadingWidth: leadingWidth ?? this.leadingWidth,
      leadingColor: leadingColor ?? this.leadingColor,
      leadingForegroundColor:
          leadingForegroundColor ?? this.leadingForegroundColor,
      leadingTextStyle: leadingTextStyle ?? this.leadingTextStyle,
      titleColor: titleColor ?? this.titleColor,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      padding: padding ?? this.padding,
      dividerColor: dividerColor ?? this.dividerColor,
      dividerWidth: dividerWidth ?? this.dividerWidth,
      trailingWidth: trailingWidth ?? this.trailingWidth,
      arrowColor: arrowColor ?? this.arrowColor,
      arrowSize: arrowSize ?? this.arrowSize,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoCardTileStyle merge(NeoCardTileStyle? other) {
    if (other == null) return this;
    return NeoCardTileStyle(
      leadingWidth: leadingWidth ?? other.leadingWidth,
      leadingColor: leadingColor ?? other.leadingColor,
      leadingForegroundColor:
          leadingForegroundColor ?? other.leadingForegroundColor,
      leadingTextStyle: leadingTextStyle ?? other.leadingTextStyle,
      titleColor: titleColor ?? other.titleColor,
      titleStyle: titleStyle ?? other.titleStyle,
      subtitleColor: subtitleColor ?? other.subtitleColor,
      subtitleStyle: subtitleStyle ?? other.subtitleStyle,
      padding: padding ?? other.padding,
      dividerColor: dividerColor ?? other.dividerColor,
      dividerWidth: dividerWidth ?? other.dividerWidth,
      trailingWidth: trailingWidth ?? other.trailingWidth,
      arrowColor: arrowColor ?? other.arrowColor,
      arrowSize: arrowSize ?? other.arrowSize,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoCardTileStyle? lerp(
    NeoCardTileStyle? a,
    NeoCardTileStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoCardTileStyle(
      leadingWidth: both(a.leadingWidth, b.leadingWidth, lerpDouble),
      leadingColor: both(a.leadingColor, b.leadingColor, Color.lerp),
      leadingForegroundColor: both(
        a.leadingForegroundColor,
        b.leadingForegroundColor,
        Color.lerp,
      ),
      leadingTextStyle: both(
        a.leadingTextStyle,
        b.leadingTextStyle,
        TextStyle.lerp,
      ),
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      subtitleColor: both(a.subtitleColor, b.subtitleColor, Color.lerp),
      subtitleStyle: both(a.subtitleStyle, b.subtitleStyle, TextStyle.lerp),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      dividerColor: both(a.dividerColor, b.dividerColor, Color.lerp),
      dividerWidth: both(a.dividerWidth, b.dividerWidth, lerpDouble),
      trailingWidth: both(a.trailingWidth, b.trailingWidth, lerpDouble),
      arrowColor: both(a.arrowColor, b.arrowColor, Color.lerp),
      arrowSize: both(a.arrowSize, b.arrowSize, lerpDouble),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoCardTileStyle &&
        other.leadingWidth == leadingWidth &&
        other.leadingColor == leadingColor &&
        other.leadingForegroundColor == leadingForegroundColor &&
        other.leadingTextStyle == leadingTextStyle &&
        other.titleColor == titleColor &&
        other.titleStyle == titleStyle &&
        other.subtitleColor == subtitleColor &&
        other.subtitleStyle == subtitleStyle &&
        other.padding == padding &&
        other.dividerColor == dividerColor &&
        other.dividerWidth == dividerWidth &&
        other.trailingWidth == trailingWidth &&
        other.arrowColor == arrowColor &&
        other.arrowSize == arrowSize;
  }

  @override
  int get hashCode => Object.hash(
    leadingWidth,
    leadingColor,
    leadingForegroundColor,
    leadingTextStyle,
    titleColor,
    titleStyle,
    subtitleColor,
    subtitleStyle,
    padding,
    dividerColor,
    dividerWidth,
    trailingWidth,
    arrowColor,
    arrowSize,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('leadingWidth', leadingWidth, defaultValue: null))
      ..add(ColorProperty('leadingColor', leadingColor, defaultValue: null))
      ..add(
        ColorProperty(
          'leadingForegroundColor',
          leadingForegroundColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'leadingTextStyle',
          leadingTextStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('subtitleColor', subtitleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'subtitleStyle',
          subtitleStyle,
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
      ..add(ColorProperty('dividerColor', dividerColor, defaultValue: null))
      ..add(DoubleProperty('dividerWidth', dividerWidth, defaultValue: null))
      ..add(DoubleProperty('trailingWidth', trailingWidth, defaultValue: null))
      ..add(ColorProperty('arrowColor', arrowColor, defaultValue: null))
      ..add(DoubleProperty('arrowSize', arrowSize, defaultValue: null));
  }
}

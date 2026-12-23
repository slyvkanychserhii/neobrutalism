import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoBadge`.
///
/// Every property is optional. A badge takes each one from the first source
/// that gives a non-null value: the `style` passed to the badge,
/// `NeoThemeData.badge`, then the built-in defaults of its variant, derived
/// from `NeoColors` and `NeoMetrics`.
@immutable
class NeoBadgeStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoBadgeStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.padding,
    this.size,
    this.dotSize,
    this.iconSize,
    this.gap,
    this.textStyle,
    this.uppercase,
    this.offset,
  });

  /// Fill of the badge.
  final Color? backgroundColor;

  /// Color of the text and icon.
  final Color? foregroundColor;

  /// Color of the border.
  final Color? borderColor;

  /// Width of the border.
  final double? borderWidth;

  /// Corner radius.
  final double? radius;

  /// Space between the border and the content.
  final EdgeInsetsGeometry? padding;

  /// Minimum width and height of a badge with text, border included.
  final double? size;

  /// Width and height of a badge without text, border included.
  final double? dotSize;

  /// Size of the icon.
  final double? iconSize;

  /// Space between the icon and the text.
  final double? gap;

  /// Style of the text; its color is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Whether the text is shown in upper case. Screen readers still get
  /// the original text.
  final bool? uppercase;

  /// Where a badge on a `child` sits: how far its centre is from the
  /// child's top-end corner, toward the end and down.
  final Offset? offset;

  /// Returns a copy with the given properties replaced.
  NeoBadgeStyle copyWith({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    double? borderWidth,
    double? radius,
    EdgeInsetsGeometry? padding,
    double? size,
    double? dotSize,
    double? iconSize,
    double? gap,
    TextStyle? textStyle,
    bool? uppercase,
    Offset? offset,
  }) {
    return NeoBadgeStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      size: size ?? this.size,
      dotSize: dotSize ?? this.dotSize,
      iconSize: iconSize ?? this.iconSize,
      gap: gap ?? this.gap,
      textStyle: textStyle ?? this.textStyle,
      uppercase: uppercase ?? this.uppercase,
      offset: offset ?? this.offset,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoBadgeStyle merge(NeoBadgeStyle? other) {
    if (other == null) return this;
    return NeoBadgeStyle(
      backgroundColor: backgroundColor ?? other.backgroundColor,
      foregroundColor: foregroundColor ?? other.foregroundColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      padding: padding ?? other.padding,
      size: size ?? other.size,
      dotSize: dotSize ?? other.dotSize,
      iconSize: iconSize ?? other.iconSize,
      gap: gap ?? other.gap,
      textStyle: textStyle ?? other.textStyle,
      uppercase: uppercase ?? other.uppercase,
      offset: offset ?? other.offset,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoBadgeStyle? lerp(NeoBadgeStyle? a, NeoBadgeStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoBadgeStyle(
      backgroundColor: both(a.backgroundColor, b.backgroundColor, Color.lerp),
      foregroundColor: both(a.foregroundColor, b.foregroundColor, Color.lerp),
      borderColor: both(a.borderColor, b.borderColor, Color.lerp),
      borderWidth: both(a.borderWidth, b.borderWidth, lerpDouble),
      radius: both(a.radius, b.radius, lerpDouble),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      size: both(a.size, b.size, lerpDouble),
      dotSize: both(a.dotSize, b.dotSize, lerpDouble),
      iconSize: both(a.iconSize, b.iconSize, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      textStyle: both(a.textStyle, b.textStyle, TextStyle.lerp),
      uppercase: pick(a.uppercase, b.uppercase),
      offset: both(a.offset, b.offset, Offset.lerp),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoBadgeStyle &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.radius == radius &&
        other.padding == padding &&
        other.size == size &&
        other.dotSize == dotSize &&
        other.iconSize == iconSize &&
        other.gap == gap &&
        other.textStyle == textStyle &&
        other.uppercase == uppercase &&
        other.offset == offset;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    foregroundColor,
    borderColor,
    borderWidth,
    radius,
    padding,
    size,
    dotSize,
    iconSize,
    gap,
    textStyle,
    uppercase,
    offset,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(
        ColorProperty('foregroundColor', foregroundColor, defaultValue: null),
      )
      ..add(ColorProperty('borderColor', borderColor, defaultValue: null))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(DoubleProperty('dotSize', dotSize, defaultValue: null))
      ..add(DoubleProperty('iconSize', iconSize, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Offset>('offset', offset, defaultValue: null));
  }
}

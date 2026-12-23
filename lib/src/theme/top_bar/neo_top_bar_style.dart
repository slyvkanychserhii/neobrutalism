import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Visual properties of `NeoTopBar`.
///
/// Every property is optional. The bar resolves each one from the first
/// source that gives a non-null value: the `style` passed to it,
/// `NeoThemeData.topBar`, then the built-in defaults derived from
/// `NeoColors`, `NeoTypography` and `NeoSpacing`.
@immutable
class NeoTopBarStyle with Diagnosticable {
  /// Creates a style. Unset properties fall through to the next source.
  const NeoTopBarStyle({
    this.titleColor,
    this.titleStyle,
    this.padding,
    this.minHeight,
    this.gap,
    this.actionSpacing,
    this.uppercase,
    this.fitTitle,
  });

  /// Color of the title.
  final Color? titleColor;

  /// Style of the title; its color is replaced by [titleColor].
  final TextStyle? titleStyle;

  /// Space around the bar's content, inside the system's insets.
  final EdgeInsetsGeometry? padding;

  /// Least height of the bar's content, the padding excluded.
  final double? minHeight;

  /// Space between the back button and the title.
  final double? gap;

  /// Space before each action.
  final double? actionSpacing;

  /// Whether the title is shown in capitals.
  final bool? uppercase;

  /// Whether the title's font shrinks for its longest word to fit
  /// on a line, instead of the word breaking.
  final bool? fitTitle;

  /// Returns a copy with the given properties replaced.
  NeoTopBarStyle copyWith({
    Color? titleColor,
    TextStyle? titleStyle,
    EdgeInsetsGeometry? padding,
    double? minHeight,
    double? gap,
    double? actionSpacing,
    bool? uppercase,
    bool? fitTitle,
  }) {
    return NeoTopBarStyle(
      titleColor: titleColor ?? this.titleColor,
      titleStyle: titleStyle ?? this.titleStyle,
      padding: padding ?? this.padding,
      minHeight: minHeight ?? this.minHeight,
      gap: gap ?? this.gap,
      actionSpacing: actionSpacing ?? this.actionSpacing,
      uppercase: uppercase ?? this.uppercase,
      fitTitle: fitTitle ?? this.fitTitle,
    );
  }

  /// Returns this style with its null properties taken from [other].
  NeoTopBarStyle merge(NeoTopBarStyle? other) {
    if (other == null) return this;
    return NeoTopBarStyle(
      titleColor: titleColor ?? other.titleColor,
      titleStyle: titleStyle ?? other.titleStyle,
      padding: padding ?? other.padding,
      minHeight: minHeight ?? other.minHeight,
      gap: gap ?? other.gap,
      actionSpacing: actionSpacing ?? other.actionSpacing,
      uppercase: uppercase ?? other.uppercase,
      fitTitle: fitTitle ?? other.fitTitle,
    );
  }

  /// Linearly interpolates between two styles.
  ///
  /// Null means "use the next source", not zero: where only one side has a
  /// value, the result switches at the midpoint.
  static NeoTopBarStyle? lerp(NeoTopBarStyle? a, NeoTopBarStyle? b, double t) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    T? pick<T>(T? x, T? y) => lerpPick(x, y, t);
    T? both<T extends Object>(T? x, T? y, T? Function(T, T, double) f) =>
        lerpBoth(x, y, t, f);
    return NeoTopBarStyle(
      titleColor: both(a.titleColor, b.titleColor, Color.lerp),
      titleStyle: both(a.titleStyle, b.titleStyle, TextStyle.lerp),
      padding: both(a.padding, b.padding, EdgeInsetsGeometry.lerp),
      minHeight: both(a.minHeight, b.minHeight, lerpDouble),
      gap: both(a.gap, b.gap, lerpDouble),
      actionSpacing: both(a.actionSpacing, b.actionSpacing, lerpDouble),
      uppercase: pick(a.uppercase, b.uppercase),
      fitTitle: pick(a.fitTitle, b.fitTitle),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTopBarStyle &&
        other.titleColor == titleColor &&
        other.titleStyle == titleStyle &&
        other.padding == padding &&
        other.minHeight == minHeight &&
        other.gap == gap &&
        other.actionSpacing == actionSpacing &&
        other.uppercase == uppercase &&
        other.fitTitle == fitTitle;
  }

  @override
  int get hashCode => Object.hash(
    titleColor,
    titleStyle,
    padding,
    minHeight,
    gap,
    actionSpacing,
    uppercase,
    fitTitle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('titleColor', titleColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'titleStyle',
          titleStyle,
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
      ..add(DoubleProperty('actionSpacing', actionSpacing, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('uppercase', uppercase, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<bool>('fitTitle', fitTitle, defaultValue: null),
      );
  }
}

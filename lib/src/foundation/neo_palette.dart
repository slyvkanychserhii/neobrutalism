import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The brand colors: seven, each once. `NeoColors.light` and
/// `NeoColors.dark` map them onto semantic roles, and mix the few shades
/// they need (dark surfaces, quiet fills, muted text) from them, so a
/// replaced color carries over to its shades.
///
/// A palette is only an input: components never read it directly. When
/// replacing colors keep the contrast pairs documented on each field; the
/// defaults meet WCAG AA and the package tests check them.
@immutable
class NeoPalette with Diagnosticable {
  /// Creates a palette. Every color defaults to the classic palette.
  const NeoPalette({
    this.ink = const Color(0xFF111111),
    this.paper = const Color(0xFFF4F1EA),
    this.white = const Color(0xFFFFFFFF),
    this.primary = const Color(0xFF1A4BFF),
    this.accent = const Color(0xFFD4F534),
    this.warning = const Color(0xFFFEF222),
    this.danger = const Color(0xFFD12B13),
  });

  /// The default palette.
  static const classic = NeoPalette();

  /// Text, borders and shadows in the light theme; the background of the
  /// dark one.
  final Color ink;

  /// The background of the light theme; text, borders and shadows in the
  /// dark one.
  final Color paper;

  /// Surfaces (cards, fields) in the light theme; text on [primary] and
  /// [danger], which must reach 4.5:1 on them.
  final Color white;

  /// Actions: blue.
  final Color primary;

  /// Accent and success, under [ink] text: lime.
  final Color accent;

  /// Cautions, under [ink] text: yellow.
  final Color warning;

  /// Destructive actions and errors: red. As text it must reach 4.5:1 on
  /// [paper] and [white].
  final Color danger;

  /// Returns a copy with the given colors replaced.
  NeoPalette copyWith({
    Color? ink,
    Color? paper,
    Color? white,
    Color? primary,
    Color? accent,
    Color? warning,
    Color? danger,
  }) {
    return NeoPalette(
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      white: white ?? this.white,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoPalette &&
        other.ink == ink &&
        other.paper == paper &&
        other.white == white &&
        other.primary == primary &&
        other.accent == accent &&
        other.warning == warning &&
        other.danger == danger;
  }

  @override
  int get hashCode =>
      Object.hash(ink, paper, white, primary, accent, warning, danger);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoPalette.classic;
    properties
      ..add(ColorProperty('ink', ink, defaultValue: d.ink))
      ..add(ColorProperty('paper', paper, defaultValue: d.paper))
      ..add(ColorProperty('white', white, defaultValue: d.white))
      ..add(ColorProperty('primary', primary, defaultValue: d.primary))
      ..add(ColorProperty('accent', accent, defaultValue: d.accent))
      ..add(ColorProperty('warning', warning, defaultValue: d.warning))
      ..add(ColorProperty('danger', danger, defaultValue: d.danger));
  }
}

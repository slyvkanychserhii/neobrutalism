import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Raw brand colors. `NeoColors.light` and `NeoColors.dark` map them onto
/// semantic roles.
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
    this.paperMuted = const Color(0xFFEAE6DC),
    this.inkMuted = const Color(0xFF66635C),
    this.night = const Color(0xFF0E0E0E),
    this.nightSurface = const Color(0xFF1A1A1A),
    this.nightMuted = const Color(0xFF242424),
    this.paperOnNightMuted = const Color(0xFFA8A49A),
    this.primary = const Color(0xFF1A4BFF),
    this.accent = const Color(0xFFD4F534),
    this.danger = const Color(0xFFD12B13),
    this.success = const Color(0xFF1E7A3C),
    this.warning = const Color(0xFFFFB800),
    this.hairlineLight = const Color(0xFFCFCABE),
    this.hairlineDark = const Color(0xFF4A4843),
  });

  /// The default palette.
  static const classic = NeoPalette();

  /// Text, icons, borders and shadows in the light theme.
  final Color ink;

  /// Light background.
  final Color paper;

  /// Light surfaces (cards, fields); text on [primary], [danger] and
  /// [success].
  final Color white;

  /// Quiet light fills: disabled controls, tracks.
  final Color paperMuted;

  /// Secondary text in the light theme; ≥ 4.5:1 on [paper], [white] and
  /// [paperMuted].
  final Color inkMuted;

  /// Dark background.
  final Color night;

  /// Dark surfaces.
  final Color nightSurface;

  /// Quiet dark fills.
  final Color nightMuted;

  /// Secondary text in the dark theme; ≥ 4.5:1 on [night], [nightSurface]
  /// and [nightMuted].
  final Color paperOnNightMuted;

  /// Action color. [white] on it must reach 4.5:1.
  final Color primary;

  /// Accent fill under [ink] text. Also the focus color in the dark theme.
  final Color accent;

  /// Destructive actions and errors. [white] on it must reach 4.5:1.
  final Color danger;

  /// Positive status. [white] on it must reach 4.5:1.
  final Color success;

  /// Caution status. [ink] on it must reach 4.5:1.
  final Color warning;

  /// Decorative lines in the light theme; never text.
  final Color hairlineLight;

  /// Decorative lines in the dark theme; never text.
  final Color hairlineDark;

  /// Returns a copy with the given colors replaced.
  NeoPalette copyWith({
    Color? ink,
    Color? paper,
    Color? white,
    Color? paperMuted,
    Color? inkMuted,
    Color? night,
    Color? nightSurface,
    Color? nightMuted,
    Color? paperOnNightMuted,
    Color? primary,
    Color? accent,
    Color? danger,
    Color? success,
    Color? warning,
    Color? hairlineLight,
    Color? hairlineDark,
  }) {
    return NeoPalette(
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      white: white ?? this.white,
      paperMuted: paperMuted ?? this.paperMuted,
      inkMuted: inkMuted ?? this.inkMuted,
      night: night ?? this.night,
      nightSurface: nightSurface ?? this.nightSurface,
      nightMuted: nightMuted ?? this.nightMuted,
      paperOnNightMuted: paperOnNightMuted ?? this.paperOnNightMuted,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      hairlineLight: hairlineLight ?? this.hairlineLight,
      hairlineDark: hairlineDark ?? this.hairlineDark,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoPalette &&
        other.ink == ink &&
        other.paper == paper &&
        other.white == white &&
        other.paperMuted == paperMuted &&
        other.inkMuted == inkMuted &&
        other.night == night &&
        other.nightSurface == nightSurface &&
        other.nightMuted == nightMuted &&
        other.paperOnNightMuted == paperOnNightMuted &&
        other.primary == primary &&
        other.accent == accent &&
        other.danger == danger &&
        other.success == success &&
        other.warning == warning &&
        other.hairlineLight == hairlineLight &&
        other.hairlineDark == hairlineDark;
  }

  @override
  int get hashCode => Object.hash(
    ink,
    paper,
    white,
    paperMuted,
    inkMuted,
    night,
    nightSurface,
    nightMuted,
    paperOnNightMuted,
    primary,
    accent,
    danger,
    success,
    warning,
    hairlineLight,
    hairlineDark,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoPalette.classic;
    properties
      ..add(ColorProperty('ink', ink, defaultValue: d.ink))
      ..add(ColorProperty('paper', paper, defaultValue: d.paper))
      ..add(ColorProperty('white', white, defaultValue: d.white))
      ..add(ColorProperty('paperMuted', paperMuted, defaultValue: d.paperMuted))
      ..add(ColorProperty('inkMuted', inkMuted, defaultValue: d.inkMuted))
      ..add(ColorProperty('night', night, defaultValue: d.night))
      ..add(
        ColorProperty(
          'nightSurface',
          nightSurface,
          defaultValue: d.nightSurface,
        ),
      )
      ..add(ColorProperty('nightMuted', nightMuted, defaultValue: d.nightMuted))
      ..add(
        ColorProperty(
          'paperOnNightMuted',
          paperOnNightMuted,
          defaultValue: d.paperOnNightMuted,
        ),
      )
      ..add(ColorProperty('primary', primary, defaultValue: d.primary))
      ..add(ColorProperty('accent', accent, defaultValue: d.accent))
      ..add(ColorProperty('danger', danger, defaultValue: d.danger))
      ..add(ColorProperty('success', success, defaultValue: d.success))
      ..add(ColorProperty('warning', warning, defaultValue: d.warning))
      ..add(
        ColorProperty(
          'hairlineLight',
          hairlineLight,
          defaultValue: d.hairlineLight,
        ),
      )
      ..add(
        ColorProperty(
          'hairlineDark',
          hairlineDark,
          defaultValue: d.hairlineDark,
        ),
      );
  }
}

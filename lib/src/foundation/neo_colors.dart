import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:neobrutalism/src/foundation/neo_palette.dart';

/// Semantic color roles. Components read colors only from here.
///
/// Build one from a [NeoPalette] with [NeoColors.light] or [NeoColors.dark],
/// or pass every role explicitly for full control.
@immutable
class NeoColors with Diagnosticable {
  /// Creates a color scheme with every role given explicitly.
  const NeoColors({
    required this.brightness,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceMuted,
    required this.onSurfaceMuted,
    required this.border,
    required this.shadow,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.inverse,
    required this.onInverse,
    required this.disabled,
    required this.onDisabled,
    required this.focus,
    required this.hairline,
    required this.scrim,
  });

  /// Light scheme: ink on paper.
  factory NeoColors.light([NeoPalette palette = NeoPalette.classic]) {
    return NeoColors(
      brightness: Brightness.light,
      background: palette.paper,
      onBackground: palette.ink,
      surface: palette.white,
      onSurface: palette.ink,
      surfaceMuted: palette.paperMuted,
      onSurfaceMuted: palette.inkMuted,
      border: palette.ink,
      shadow: palette.ink,
      primary: palette.primary,
      onPrimary: palette.white,
      accent: palette.accent,
      onAccent: palette.ink,
      danger: palette.danger,
      onDanger: palette.white,
      success: palette.success,
      onSuccess: palette.white,
      warning: palette.warning,
      onWarning: palette.ink,
      inverse: palette.ink,
      onInverse: palette.accent,
      disabled: palette.paperMuted,
      onDisabled: palette.inkMuted,
      focus: palette.primary,
      hairline: palette.hairlineLight,
      scrim: palette.ink.withValues(alpha: 0.55),
    );
  }

  /// Dark scheme: paper on night. The focus ring uses [NeoPalette.accent],
  /// because [NeoPalette.primary] is too dark on a near-black background.
  factory NeoColors.dark([NeoPalette palette = NeoPalette.classic]) {
    return NeoColors(
      brightness: Brightness.dark,
      background: palette.night,
      onBackground: palette.paper,
      surface: palette.nightSurface,
      onSurface: palette.paper,
      surfaceMuted: palette.nightMuted,
      onSurfaceMuted: palette.paperOnNightMuted,
      border: palette.paper,
      shadow: palette.paper,
      primary: palette.primary,
      onPrimary: palette.white,
      accent: palette.accent,
      onAccent: palette.ink,
      danger: palette.danger,
      onDanger: palette.white,
      success: palette.success,
      onSuccess: palette.white,
      warning: palette.warning,
      onWarning: palette.ink,
      inverse: palette.accent,
      onInverse: palette.ink,
      disabled: palette.nightMuted,
      onDisabled: palette.paperOnNightMuted,
      focus: palette.accent,
      hairline: palette.hairlineDark,
      scrim: palette.night.withValues(alpha: 0.7),
    );
  }

  /// Whether this scheme is light or dark.
  final Brightness brightness;

  /// Screen background.
  final Color background;

  /// Text and icons on [background].
  final Color onBackground;

  /// Cards, fields, secondary buttons.
  final Color surface;

  /// Text and icons on [surface].
  final Color onSurface;

  /// Quiet fills: tracks, rest blocks.
  final Color surfaceMuted;

  /// Secondary text and icons. Reaches 4.5:1 on [background], [surface]
  /// and [surfaceMuted].
  final Color onSurfaceMuted;

  /// Borders of boxes and controls.
  final Color border;

  /// Hard shadows.
  final Color shadow;

  /// Main action color.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// Accent fill.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Destructive actions and errors.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// Positive status.
  final Color success;

  /// Text and icons on [success].
  final Color onSuccess;

  /// Caution status.
  final Color warning;

  /// Text and icons on [warning].
  final Color onWarning;

  /// Strong inverted fill: selected chips, tooltips, toasts.
  final Color inverse;

  /// Text and icons on [inverse].
  final Color onInverse;

  /// Fill of disabled controls.
  final Color disabled;

  /// Text, icons and borders of disabled controls.
  final Color onDisabled;

  /// Keyboard focus indicator. Reaches 3:1 on [background] and
  /// [surface].
  final Color focus;

  /// Thin decorative lines; never text.
  final Color hairline;

  /// Dim layer behind dialogs and sheets.
  final Color scrim;

  /// Whether this is a dark scheme.
  bool get isDark => brightness == Brightness.dark;

  /// Returns a copy with the given roles replaced.
  NeoColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? surfaceMuted,
    Color? onSurfaceMuted,
    Color? border,
    Color? shadow,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? onDanger,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? inverse,
    Color? onInverse,
    Color? disabled,
    Color? onDisabled,
    Color? focus,
    Color? hairline,
    Color? scrim,
  }) {
    return NeoColors(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      inverse: inverse ?? this.inverse,
      onInverse: onInverse ?? this.onInverse,
      disabled: disabled ?? this.disabled,
      onDisabled: onDisabled ?? this.onDisabled,
      focus: focus ?? this.focus,
      hairline: hairline ?? this.hairline,
      scrim: scrim ?? this.scrim,
    );
  }

  /// Linearly interpolates between two schemes. [brightness] switches at
  /// the midpoint.
  static NeoColors lerp(NeoColors a, NeoColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return NeoColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: c(a.background, b.background),
      onBackground: c(a.onBackground, b.onBackground),
      surface: c(a.surface, b.surface),
      onSurface: c(a.onSurface, b.onSurface),
      surfaceMuted: c(a.surfaceMuted, b.surfaceMuted),
      onSurfaceMuted: c(a.onSurfaceMuted, b.onSurfaceMuted),
      border: c(a.border, b.border),
      shadow: c(a.shadow, b.shadow),
      primary: c(a.primary, b.primary),
      onPrimary: c(a.onPrimary, b.onPrimary),
      accent: c(a.accent, b.accent),
      onAccent: c(a.onAccent, b.onAccent),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      success: c(a.success, b.success),
      onSuccess: c(a.onSuccess, b.onSuccess),
      warning: c(a.warning, b.warning),
      onWarning: c(a.onWarning, b.onWarning),
      inverse: c(a.inverse, b.inverse),
      onInverse: c(a.onInverse, b.onInverse),
      disabled: c(a.disabled, b.disabled),
      onDisabled: c(a.onDisabled, b.onDisabled),
      focus: c(a.focus, b.focus),
      hairline: c(a.hairline, b.hairline),
      scrim: c(a.scrim, b.scrim),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoColors &&
        other.brightness == brightness &&
        other.background == background &&
        other.onBackground == onBackground &&
        other.surface == surface &&
        other.onSurface == onSurface &&
        other.surfaceMuted == surfaceMuted &&
        other.onSurfaceMuted == onSurfaceMuted &&
        other.border == border &&
        other.shadow == shadow &&
        other.primary == primary &&
        other.onPrimary == onPrimary &&
        other.accent == accent &&
        other.onAccent == onAccent &&
        other.danger == danger &&
        other.onDanger == onDanger &&
        other.success == success &&
        other.onSuccess == onSuccess &&
        other.warning == warning &&
        other.onWarning == onWarning &&
        other.inverse == inverse &&
        other.onInverse == onInverse &&
        other.disabled == disabled &&
        other.onDisabled == onDisabled &&
        other.focus == focus &&
        other.hairline == hairline &&
        other.scrim == scrim;
  }

  @override
  int get hashCode => Object.hashAll([
    brightness,
    background,
    onBackground,
    surface,
    onSurface,
    surfaceMuted,
    onSurfaceMuted,
    border,
    shadow,
    primary,
    onPrimary,
    accent,
    onAccent,
    danger,
    onDanger,
    success,
    onSuccess,
    warning,
    onWarning,
    inverse,
    onInverse,
    disabled,
    onDisabled,
    focus,
    hairline,
    scrim,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('onBackground', onBackground))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('onSurface', onSurface))
      ..add(ColorProperty('surfaceMuted', surfaceMuted))
      ..add(ColorProperty('onSurfaceMuted', onSurfaceMuted))
      ..add(ColorProperty('border', border))
      ..add(ColorProperty('shadow', shadow))
      ..add(ColorProperty('primary', primary))
      ..add(ColorProperty('onPrimary', onPrimary))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('onAccent', onAccent))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('onDanger', onDanger))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('onSuccess', onSuccess))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('onWarning', onWarning))
      ..add(ColorProperty('inverse', inverse))
      ..add(ColorProperty('onInverse', onInverse))
      ..add(ColorProperty('disabled', disabled))
      ..add(ColorProperty('onDisabled', onDisabled))
      ..add(ColorProperty('focus', focus))
      ..add(ColorProperty('hairline', hairline))
      ..add(ColorProperty('scrim', scrim));
  }
}

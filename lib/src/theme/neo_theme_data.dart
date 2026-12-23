import 'package:flutter/foundation.dart';
import 'package:neobrutalism/src/foundation/neo_colors.dart';
import 'package:neobrutalism/src/foundation/neo_metrics.dart';
import 'package:neobrutalism/src/foundation/neo_motion.dart';
import 'package:neobrutalism/src/foundation/neo_palette.dart';
import 'package:neobrutalism/src/foundation/neo_spacing.dart';
import 'package:neobrutalism/src/foundation/neo_typography.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';

/// Everything that defines the look of the kit: colors, metrics, spacing,
/// typography, motion and component themes.
///
/// Provide it to a subtree with `NeoTheme`, read it with
/// `NeoTheme.of(context)` or `context.neo`.
@immutable
class NeoThemeData with Diagnosticable {
  /// Creates a theme.
  ///
  /// [colors] defaults to a scheme built from [palette] for [brightness].
  /// [typography] defaults to [NeoTypography.standard].
  factory NeoThemeData({
    Brightness brightness = Brightness.light,
    NeoPalette palette = NeoPalette.classic,
    NeoColors? colors,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
  }) {
    return NeoThemeData.raw(
      colors:
          colors ??
          switch (brightness) {
            Brightness.light => NeoColors.light(palette),
            Brightness.dark => NeoColors.dark(palette),
          },
      metrics: metrics,
      spacing: spacing,
      typography: typography ?? NeoTypography.standard(),
      motion: motion,
      button: button,
    );
  }

  /// A light theme.
  factory NeoThemeData.light({
    NeoPalette palette = NeoPalette.classic,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
  }) => NeoThemeData(
    palette: palette,
    metrics: metrics,
    spacing: spacing,
    typography: typography,
    motion: motion,
    button: button,
  );

  /// A dark theme.
  factory NeoThemeData.dark({
    NeoPalette palette = NeoPalette.classic,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
  }) => NeoThemeData(
    brightness: Brightness.dark,
    palette: palette,
    metrics: metrics,
    spacing: spacing,
    typography: typography,
    motion: motion,
    button: button,
  );

  /// Creates a theme with every part given explicitly.
  const NeoThemeData.raw({
    required this.colors,
    required this.metrics,
    required this.spacing,
    required this.typography,
    required this.motion,
    this.button = const NeoButtonThemeData(),
  });

  /// Semantic colors.
  final NeoColors colors;

  /// Stroke, radius, shadow and minimum sizes.
  final NeoMetrics metrics;

  /// Spacing scale.
  final NeoSpacing spacing;

  /// Text styles.
  final NeoTypography typography;

  /// Animation durations and curves.
  final NeoMotion motion;

  /// Theme of `NeoButton`, `NeoIconButton` and `NeoLinkButton`.
  final NeoButtonThemeData button;

  /// Whether the theme is light or dark.
  Brightness get brightness => colors.brightness;

  /// Whether this is a dark theme.
  bool get isDark => colors.isDark;

  /// Returns a copy with the given parts replaced.
  NeoThemeData copyWith({
    NeoColors? colors,
    NeoMetrics? metrics,
    NeoSpacing? spacing,
    NeoTypography? typography,
    NeoMotion? motion,
    NeoButtonThemeData? button,
  }) {
    return NeoThemeData.raw(
      colors: colors ?? this.colors,
      metrics: metrics ?? this.metrics,
      spacing: spacing ?? this.spacing,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
      button: button ?? this.button,
    );
  }

  /// Linearly interpolates between two themes.
  static NeoThemeData lerp(NeoThemeData a, NeoThemeData b, double t) {
    if (identical(a, b)) return a;
    return NeoThemeData.raw(
      colors: NeoColors.lerp(a.colors, b.colors, t),
      metrics: NeoMetrics.lerp(a.metrics, b.metrics, t),
      spacing: NeoSpacing.lerp(a.spacing, b.spacing, t),
      typography: NeoTypography.lerp(a.typography, b.typography, t),
      motion: NeoMotion.lerp(a.motion, b.motion, t),
      button: NeoButtonThemeData.lerp(a.button, b.button, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoThemeData &&
        other.colors == colors &&
        other.metrics == metrics &&
        other.spacing == spacing &&
        other.typography == typography &&
        other.motion == motion &&
        other.button == button;
  }

  @override
  int get hashCode =>
      Object.hash(colors, metrics, spacing, typography, motion, button);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NeoColors>('colors', colors))
      ..add(DiagnosticsProperty<NeoMetrics>('metrics', metrics))
      ..add(DiagnosticsProperty<NeoSpacing>('spacing', spacing))
      ..add(DiagnosticsProperty<NeoTypography>('typography', typography))
      ..add(DiagnosticsProperty<NeoMotion>('motion', motion))
      ..add(DiagnosticsProperty<NeoButtonThemeData>('button', button));
  }
}

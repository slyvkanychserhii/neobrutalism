import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/button/neo_button_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// Theme of the button family, part of `NeoThemeData.button`.
///
/// For a `NeoButton` the sources are, from strongest: the button's `style`,
/// the style of its variant here ([primary], [secondary], [accent],
/// [danger]), [style], built-in defaults. A `NeoIconButton` puts [icon]
/// before its variant; a `NeoLinkButton` uses only [link].
@immutable
class NeoButtonThemeData with Diagnosticable {
  /// Creates a button theme. Everything is optional.
  const NeoButtonThemeData({
    this.style,
    this.primary,
    this.secondary,
    this.accent,
    this.danger,
    this.icon,
    this.link,
  });

  /// Applies to every `NeoButton` and `NeoIconButton` variant.
  final NeoButtonStyle? style;

  /// Applies to `NeoButton()` and `NeoIconButton.primary()`.
  final NeoButtonStyle? primary;

  /// Applies to `NeoButton.secondary()` and `NeoIconButton()`.
  final NeoButtonStyle? secondary;

  /// Applies to the `.accent()` variants.
  final NeoButtonStyle? accent;

  /// Applies to the `.danger()` variants.
  final NeoButtonStyle? danger;

  /// Applies to every `NeoIconButton`, before its variant.
  final NeoButtonStyle? icon;

  /// Applies to `NeoLinkButton`.
  final NeoButtonStyle? link;

  /// Returns a copy with the given styles replaced.
  NeoButtonThemeData copyWith({
    NeoButtonStyle? style,
    NeoButtonStyle? primary,
    NeoButtonStyle? secondary,
    NeoButtonStyle? accent,
    NeoButtonStyle? danger,
    NeoButtonStyle? icon,
    NeoButtonStyle? link,
  }) {
    return NeoButtonThemeData(
      style: style ?? this.style,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      danger: danger ?? this.danger,
      icon: icon ?? this.icon,
      link: link ?? this.link,
    );
  }

  /// Linearly interpolates between two button themes.
  static NeoButtonThemeData lerp(
    NeoButtonThemeData a,
    NeoButtonThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return NeoButtonThemeData(
      style: NeoButtonStyle.lerp(a.style, b.style, t),
      primary: NeoButtonStyle.lerp(a.primary, b.primary, t),
      secondary: NeoButtonStyle.lerp(a.secondary, b.secondary, t),
      accent: NeoButtonStyle.lerp(a.accent, b.accent, t),
      danger: NeoButtonStyle.lerp(a.danger, b.danger, t),
      icon: NeoButtonStyle.lerp(a.icon, b.icon, t),
      link: NeoButtonStyle.lerp(a.link, b.link, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoButtonThemeData &&
        other.style == style &&
        other.primary == primary &&
        other.secondary == secondary &&
        other.accent == accent &&
        other.danger == danger &&
        other.icon == icon &&
        other.link == link;
  }

  @override
  int get hashCode =>
      Object.hash(style, primary, secondary, accent, danger, icon, link);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, value) in [
      ('style', style),
      ('primary', primary),
      ('secondary', secondary),
      ('accent', accent),
      ('danger', danger),
      ('icon', icon),
      ('link', link),
    ]) {
      properties.add(
        DiagnosticsProperty<NeoButtonStyle>(name, value, defaultValue: null),
      );
    }
  }
}

/// Overrides the button theme for a subtree.
class NeoButtonTheme extends InheritedTheme {
  /// Provides [data] to the buttons in [child].
  const NeoButtonTheme({required this.data, required super.child, super.key});

  /// The button theme for the subtree.
  final NeoButtonThemeData data;

  /// The nearest [NeoButtonTheme], or `NeoThemeData.button` of the nearest
  /// `NeoTheme`.
  static NeoButtonThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeoButtonTheme>()?.data ??
      NeoTheme.of(context).button;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NeoButtonTheme(data: data, child: child);

  @override
  bool updateShouldNotify(NeoButtonTheme oldWidget) => data != oldWidget.data;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NeoButtonThemeData>('data', data));
  }
}

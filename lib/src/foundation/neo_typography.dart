import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Text styles of the kit.
///
/// Styles carry no color: components pick a color from `NeoColors` for
/// the surface the text sits on.
@immutable
class NeoTypography with Diagnosticable {
  /// Creates typography with every style given explicitly.
  const NeoTypography({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
    required this.button,
  });

  /// The default type scale on the given families.
  ///
  /// [displayFamily] is used for [display], [headline], [title] and
  /// [button]; [textFamily] for the rest. Both default to the fonts bundled
  /// with this package (Oswald and Manrope, with Cyrillic). For fonts
  /// declared by your app pass `package: null`.
  factory NeoTypography.standard({
    String displayFamily = 'Oswald',
    String textFamily = 'Manrope',
    String? package = bundledFontsPackage,
  }) {
    TextStyle style(
      String family,
      double size,
      FontWeight weight,
      double height, [
      double letterSpacing = 0,
    ]) => TextStyle(
      fontFamily: family,
      package: package,
      fontSize: size,
      fontWeight: weight,
      // The bundled fonts are variable: set the axis as well as the weight
      // so every platform renders the same thickness.
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      height: height,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: letterSpacing,
    );

    return NeoTypography(
      display: style(displayFamily, 48, FontWeight.w700, 1.05, -0.5),
      headline: style(displayFamily, 32, FontWeight.w700, 1.1),
      title: style(displayFamily, 22, FontWeight.w600, 1.2),
      body: style(textFamily, 16, FontWeight.w500, 1.45),
      bodyStrong: style(textFamily, 16, FontWeight.w700, 1.45),
      label: style(textFamily, 14, FontWeight.w700, 1.3, 0.2),
      caption: style(textFamily, 13, FontWeight.w500, 1.35),
      button: style(displayFamily, 16, FontWeight.w600, 1.2, 0.8),
    );
  }

  /// Name of the package that bundles Oswald and Manrope.
  static const bundledFontsPackage = 'neobrutalism';

  /// Hero numbers and screen titles.
  final TextStyle display;

  /// Section headlines.
  final TextStyle headline;

  /// Card and dialog titles.
  final TextStyle title;

  /// Running text.
  final TextStyle body;

  /// Emphasized running text, list item titles.
  final TextStyle bodyStrong;

  /// Field labels, tags, small controls.
  final TextStyle label;

  /// Hints, helper and secondary text.
  final TextStyle caption;

  /// Button labels.
  final TextStyle button;

  /// Returns a copy with the given styles replaced.
  NeoTypography copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? button,
  }) {
    return NeoTypography(
      display: display ?? this.display,
      headline: headline ?? this.headline,
      title: title ?? this.title,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      button: button ?? this.button,
    );
  }

  /// Returns a copy where every style is merged with [style], e.g. to set
  /// a color or `fontFamilyFallback` for all of them.
  NeoTypography apply(TextStyle style) {
    return NeoTypography(
      display: display.merge(style),
      headline: headline.merge(style),
      title: title.merge(style),
      body: body.merge(style),
      bodyStrong: bodyStrong.merge(style),
      label: label.merge(style),
      caption: caption.merge(style),
      button: button.merge(style),
    );
  }

  /// Linearly interpolates between two typographies.
  static NeoTypography lerp(NeoTypography a, NeoTypography b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return NeoTypography(
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      body: s(a.body, b.body),
      bodyStrong: s(a.bodyStrong, b.bodyStrong),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
      button: s(a.button, b.button),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoTypography &&
        other.display == display &&
        other.headline == headline &&
        other.title == title &&
        other.body == body &&
        other.bodyStrong == bodyStrong &&
        other.label == label &&
        other.caption == caption &&
        other.button == button;
  }

  @override
  int get hashCode => Object.hash(
    display,
    headline,
    title,
    body,
    bodyStrong,
    label,
    caption,
    button,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('headline', headline))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('bodyStrong', bodyStrong))
      ..add(DiagnosticsProperty<TextStyle>('label', label))
      ..add(DiagnosticsProperty<TextStyle>('caption', caption))
      ..add(DiagnosticsProperty<TextStyle>('button', button));
  }
}

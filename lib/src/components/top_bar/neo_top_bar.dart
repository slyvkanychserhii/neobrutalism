import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/top_bar/neo_top_bar_style.dart';

/// The bar at the top of a screen: a back button, the screen's title in
/// capitals, and actions at the end.
///
/// It lies on the page, with no fill and no border. The back button shows
/// when [onBack] is given, or, with [automaticallyImplyBack], when the
/// route can be left (`ModalRoute.impliesAppBarDismissal`); it then pops
/// it with `Navigator.maybePop`. [backLabel] is read by screen readers.
///
/// A long title wraps; with `NeoTopBarStyle.fitTitle` (the default) its
/// font shrinks so that its longest word fits on a line rather than
/// breaking. Screen readers read the title as a heading.
///
/// The bar keeps out of the system's top and side insets (a notch, the
/// status bar), so it can be placed at the very top of the screen.
///
/// Its look comes from [style], then `NeoThemeData.topBar`, then defaults
/// derived from the theme.
class NeoTopBar extends StatelessWidget {
  /// Creates a top bar.
  const NeoTopBar({
    required this.title,
    super.key,
    this.onBack,
    this.backLabel = 'Back',
    this.automaticallyImplyBack = true,
    this.actions = const [],
    this.style,
  });

  /// The screen's title.
  final String title;

  /// Called by the back button; it shows when this is given.
  final VoidCallback? onBack;

  /// Label of the back button for screen readers.
  final String backLabel;

  /// Whether a back button that pops the route shows when [onBack] is null
  /// and the route can be left.
  final bool automaticallyImplyBack;

  /// Widgets at the end, usually `NeoIconButton`s.
  final List<Widget> actions;

  /// Overrides the theme's top bar style.
  final NeoTopBarStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTopBarStyle>([
      style,
      neo.topBar,
      _defaults(neo),
    ]);
    var onBack = this.onBack;
    if (onBack == null && automaticallyImplyBack) {
      final route = ModalRoute.of(context);
      if (route?.impliesAppBarDismissal ?? false) {
        onBack = () => Navigator.maybePop(context);
      }
    }
    final insets = MediaQuery.paddingOf(context);
    final spacing = layers.value((s) => s.actionSpacing);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: insets.top,
          left: insets.left,
          right: insets.right,
        ),
        child: Padding(
          padding: layers.value((s) => s.padding),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: layers.value((s) => s.minHeight),
            ),
            child: Row(
              children: [
                if (onBack != null) ...[
                  NeoIconButton(
                    icon: const Icon(NeoIcons.arrowBack),
                    semanticLabel: backLabel,
                    onPressed: onBack,
                  ),
                  SizedBox(width: layers.value((s) => s.gap)),
                ],
                Expanded(
                  child: _Title(title: title, layers: layers),
                ),
                for (final action in actions) ...[
                  SizedBox(width: spacing),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(FlagProperty('back', value: onBack != null, ifTrue: 'has onBack'))
      ..add(IntProperty('actions', actions.length));
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.title, required this.layers});

  final String title;
  final NeoStyleLayers<NeoTopBarStyle> layers;

  @override
  Widget build(BuildContext context) {
    final text = layers.value((s) => s.uppercase) ? title.toUpperCase() : title;
    final style = layers
        .value((s) => s.titleStyle)
        .copyWith(color: layers.value((s) => s.titleColor));
    if (!layers.value((s) => s.fitTitle)) {
      return Semantics(header: true, child: Text(text, style: style));
    }
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        header: true,
        child: Text(
          text,
          style: neoFitLongestWord(
            text: text,
            style: style,
            maxWidth: constraints.maxWidth,
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

/// [style] with its font shrunk so that the longest word of [text] fits
/// in [maxWidth]; [style] itself when it fits already.
@visibleForTesting
TextStyle neoFitLongestWord({
  required String text,
  required TextStyle style,
  required double maxWidth,
  required TextScaler textScaler,
  required TextDirection textDirection,
}) {
  if (!maxWidth.isFinite || maxWidth <= 0) return style;
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  if (widest <= maxWidth) return style;
  // A little under the exact ratio, for rounding in the layout.
  final size = style.fontSize ?? 14;
  return style.copyWith(fontSize: size * maxWidth / widest * 0.98);
}

NeoTopBarStyle _defaults(NeoThemeData neo) {
  final s = neo.spacing;
  return NeoTopBarStyle(
    titleColor: neo.colors.onBackground,
    titleStyle: neo.typography.title,
    padding: EdgeInsets.zero,
    minHeight: 56,
    gap: s.sm,
    actionSpacing: s.xs,
    uppercase: true,
    fitTitle: true,
  );
}

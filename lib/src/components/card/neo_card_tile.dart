import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/card/neo_card.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/theme/card/neo_card_style.dart';
import 'package:neobrutalism/src/theme/card_tile/neo_card_tile_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A card in a row, as neo_ui's tile: a colored block at the start with a
/// short code or an icon, the title in capitals with a subtitle under it,
/// and, when it can be pressed, an arrow in a block at the end.
///
/// With [onPressed] the whole tile is one button, a [NeoCard] with its
/// shadow, hover and press; without it, the tile lies flat, with no
/// shadow. [trailing] takes the arrow's place.
class NeoCardTile extends StatelessWidget {
  /// Creates a card tile.
  const NeoCardTile({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.leadingColor,
    this.leadingForegroundColor,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
    this.cardStyle,
  });

  /// The title, shown in capitals.
  final String title;

  /// A line under the title.
  final String? subtitle;

  /// The leading block's content, as a short code or an icon; no block
  /// when null.
  final Widget? leading;

  /// The leading block's fill, over the style's.
  final Color? leadingColor;

  /// The leading block's text and icon color, over the style's.
  final Color? leadingForegroundColor;

  /// Shown at the end in place of the arrow.
  final Widget? trailing;

  /// Makes the tile a button, called on tap, Enter or Space.
  final VoidCallback? onPressed;

  /// Makes the tile a button, called on long press.
  final VoidCallback? onLongPress;

  /// See `NeoCard.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoCard.autofocus`.
  final bool autofocus;

  /// Read by screen readers in place of the title and subtitle.
  final String? semanticLabel;

  /// Overrides the theme's card tile style.
  final NeoCardTileStyle? style;

  /// Overrides the surface's style, the theme's card style otherwise.
  final NeoCardStyle? cardStyle;

  /// Whether the tile reacts to input.
  bool get interactive => onPressed != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoCardTileStyle>([
      style,
      neo.cardTile,
      neoCardTileDefaults(neo),
    ]);
    final divider = BorderSide(
      color: layers.value((s) => s.dividerColor),
      width: layers.value((s) => s.dividerWidth),
    );
    final leadingFill = leadingColor ?? layers.value((s) => s.leadingColor);
    final leadingInk =
        leadingForegroundColor ?? layers.value((s) => s.leadingForegroundColor);
    final leading = this.leading;
    final trailing = this.trailing;

    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading != null)
            Container(
              width: layers.value((s) => s.leadingWidth),
              decoration: BoxDecoration(
                color: leadingFill,
                border: BorderDirectional(end: divider),
              ),
              alignment: Alignment.center,
              child: IconTheme.merge(
                data: IconThemeData(color: leadingInk),
                child: DefaultTextStyle.merge(
                  style: layers
                      .value((s) => s.leadingTextStyle)
                      .copyWith(color: leadingInk),
                  maxLines: 1,
                  child: leading,
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: layers.value((s) => s.padding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: layers
                        .value((s) => s.titleStyle)
                        .copyWith(color: layers.value((s) => s.titleColor)),
                  ),
                  if (subtitle case final subtitle?) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: layers
                          .value((s) => s.subtitleStyle)
                          .copyWith(
                            color: layers.value((s) => s.subtitleColor),
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (trailing != null)
            trailing
          else if (interactive)
            ExcludeSemantics(
              child: Container(
                width: layers.value((s) => s.trailingWidth),
                decoration: BoxDecoration(
                  border: BorderDirectional(start: divider),
                ),
                child: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? NeoIcons.arrowBack
                      : NeoIcons.arrowForward,
                  size: layers.value((s) => s.arrowSize),
                  color: layers.value((s) => s.arrowColor),
                ),
              ),
            ),
        ],
      ),
    );

    final radius = cardStyle?.radius ?? neo.card.radius ?? neo.metrics.radius;
    final surface = const NeoCardStyle(padding: EdgeInsets.zero)
        .merge(
          interactive
              ? null
              : const NeoCardStyle(
                  shadowOffset: WidgetStatePropertyAll(Offset.zero),
                ),
        )
        .merge(cardStyle);
    return MergeSemantics(
      child: Semantics(
        label: semanticLabel,
        child: ExcludeSemantics(
          excluding: semanticLabel != null,
          child: NeoCard(
            onPressed: onPressed,
            onLongPress: onLongPress,
            focusNode: focusNode,
            autofocus: autofocus,
            clipBehavior: radius > 0 ? Clip.antiAlias : Clip.none,
            style: surface,
            child: row,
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
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(
        FlagProperty('interactive', value: interactive, ifTrue: 'interactive'),
      );
  }
}

/// The built-in card tile style for [neo]: neo_ui's, a primary leading
/// block 56 wide.
@visibleForTesting
NeoCardTileStyle neoCardTileDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  return NeoCardTileStyle(
    leadingWidth: 56,
    leadingColor: c.primary,
    leadingForegroundColor: c.onPrimary,
    leadingTextStyle: t.title,
    titleColor: c.onSurface,
    titleStyle: t.title,
    subtitleColor: c.onSurfaceMuted,
    subtitleStyle: t.caption,
    padding: EdgeInsets.all(s.sm),
    dividerColor: c.border,
    dividerWidth: m.borderWidth,
    trailingWidth: 56,
    arrowColor: c.onSurface,
    arrowSize: 24,
  );
}

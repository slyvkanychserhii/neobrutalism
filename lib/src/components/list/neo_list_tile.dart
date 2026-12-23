import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/list/neo_list_group_style.dart';
import 'package:neobrutalism/src/theme/list/neo_list_tile_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A row of a list: a leading icon or widget, a title with an optional
/// subtitle, and at the end a short value and a chevron, or any widget.
///
/// With [onTap] the whole row is a button: hovered or pressed it takes
/// the accent, and a chevron shows at the end unless [trailing] is given.
/// Without it the row only shows, read by screen readers as one piece.
/// [destructive] paints the leading icon in the danger color, for rows
/// that delete or sign out; the text stays readable.
///
/// Rows are usually stacked in a [NeoListGroup]. The look comes from
/// [style], then `NeoThemeData.listTile`, then defaults derived from the
/// theme.
class NeoListTile extends StatelessWidget {
  /// Creates a list row.
  const NeoListTile({
    required this.title,
    super.key,
    this.subtitle,
    this.icon,
    this.leading,
    this.value,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.semanticLabel,
    this.style,
  }) : assert(
         icon == null || leading == null,
         'Give an icon or a leading widget, not both',
       );

  /// The row's main text.
  final String title;

  /// Smaller text under the title.
  final String? subtitle;

  /// An icon at the start.
  final IconData? icon;

  /// A widget at the start instead of [icon], such as a `NeoAvatar`.
  final Widget? leading;

  /// A short current value at the end, such as "07:00" or "English".
  final String? value;

  /// A widget at the end instead of [value] and the chevron, such as a
  /// `NeoSwitch`.
  final Widget? trailing;

  /// Called when the row is tapped; the row is a button when given.
  final VoidCallback? onTap;

  /// Whether the row can be tapped; a disabled row is greyed.
  final bool enabled;

  /// Whether the leading icon takes the danger color.
  final bool destructive;

  /// Label for screen readers instead of the texts.
  final String? semanticLabel;

  /// Overrides the theme's list tile style.
  final NeoListTileStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoListTileStyle>([
      style,
      neo.listTile,
      _tileDefaults(neo, destructive: destructive),
    ]);
    final onTap = enabled ? this.onTap : null;
    if (this.onTap == null) {
      final states = <WidgetState>{if (!enabled) WidgetState.disabled};
      return MergeSemantics(
        child: Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(
            excluding: semanticLabel != null,
            child: _content(context, layers, states, chevron: false),
          ),
        ),
      );
    }
    return NeoInteraction(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states) {
        final ring = neo.metrics.focusRingWidth;
        final gap = neo.metrics.focusRingGap;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            _content(context, layers, states, chevron: trailing == null),
            // Inside the row: outside, it would lie on the group's lines.
            if (states.contains(WidgetState.focused))
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(gap),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: layers.resolve((s) => s.focusColor, states),
                        width: ring,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _content(
    BuildContext context,
    NeoStyleLayers<NeoListTileStyle> layers,
    Set<WidgetState> states, {
    required bool chevron,
  }) {
    final gap = layers.value((s) => s.gap);
    final iconColor = layers.resolve((s) => s.iconColor, states);
    final iconSize = layers.value((s) => s.iconSize);
    final subtitle = this.subtitle;
    final value = this.value;
    final trailing = this.trailing;
    final leading =
        this.leading ??
        (icon == null ? null : Icon(icon, size: iconSize, color: iconColor));
    return ColoredBox(
      color: layers.resolve((s) => s.backgroundColor, states),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: layers.value((s) => s.minHeight),
        ),
        child: Padding(
          padding: layers.value((s) => s.padding),
          child: Row(
            children: [
              if (leading != null) ...[leading, SizedBox(width: gap)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: layers
                          .value((s) => s.titleStyle)
                          .copyWith(
                            color: layers.resolve((s) => s.titleColor, states),
                          ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: layers
                            .value((s) => s.subtitleStyle)
                            .copyWith(
                              color: layers.resolve(
                                (s) => s.subtitleColor,
                                states,
                              ),
                            ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: gap),
                trailing,
              ] else ...[
                if (value != null) ...[
                  SizedBox(width: gap),
                  Text(
                    value,
                    style: layers
                        .value((s) => s.valueStyle)
                        .copyWith(
                          color: layers.resolve((s) => s.valueColor, states),
                        ),
                  ),
                ],
                if (chevron)
                  ExcludeSemantics(
                    // The chevron goes with the text, not the icon: it stays
                    // ink on a destructive row.
                    child: Icon(
                      NeoIcons.chevronRight,
                      size: iconSize,
                      color: layers.resolve((s) => s.titleColor, states),
                    ),
                  ),
              ],
            ],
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
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        FlagProperty('destructive', value: destructive, ifTrue: 'destructive'),
      );
  }
}

/// Rows in one bordered box with a hard shadow, split by thin lines, with
/// an optional title above: a settings or profile section.
///
/// The look comes from [style], then `NeoThemeData.listGroup`, then
/// defaults derived from the theme.
class NeoListGroup extends StatelessWidget {
  /// Creates a group of rows.
  const NeoListGroup({
    required this.children,
    super.key,
    this.title,
    this.style,
  });

  /// The rows, usually [NeoListTile]s.
  final List<Widget> children;

  /// A heading above the box.
  final String? title;

  /// Overrides the theme's list group style.
  final NeoListGroupStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoListGroupStyle>([
      style,
      neo.listGroup,
      _groupDefaults(neo),
    ]);
    final title = this.title;
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final divider = SizedBox(
      height: layers.value((s) => s.dividerWidth),
      child: ColoredBox(color: layers.value((s) => s.dividerColor)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Semantics(
            header: true,
            child: Text(
              layers.value((s) => s.uppercase) ? title.toUpperCase() : title,
              style: layers
                  .value((s) => s.titleStyle)
                  .copyWith(color: layers.value((s) => s.titleColor)),
            ),
          ),
          SizedBox(height: layers.value((s) => s.titleGap)),
        ],
        NeoSurface(
          color: layers.value((s) => s.backgroundColor),
          borderColor: layers.value((s) => s.borderColor),
          shadowColor: layers.value((s) => s.shadowColor),
          shadowOffset: layers.value((s) => s.shadowOffset),
          borderWidth: borderWidth,
          radius: radius,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              math.max(0, radius - borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) divider,
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

NeoListTileStyle _tileDefaults(NeoThemeData neo, {required bool destructive}) {
  final c = neo.colors;
  final s = neo.spacing;
  const clear = Color(0x00000000);
  // Hovered or pressed: the accent, as a menu item.
  final active = WidgetState.hovered | WidgetState.pressed;
  return NeoListTileStyle(
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: clear,
      active: c.accent,
      WidgetState.any: clear,
    }),
    titleColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      active: c.onAccent,
      WidgetState.any: c.onSurface,
    }),
    subtitleColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      active: c.onAccent,
      WidgetState.any: c.onSurfaceMuted,
    }),
    iconColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      active: c.onAccent,
      WidgetState.any: destructive ? c.dangerText : c.onSurface,
    }),
    valueColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      active: c.onAccent,
      WidgetState.any: c.onSurfaceMuted,
    }),
    focusColor: WidgetStatePropertyAll(c.focus),
    padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.xs),
    minHeight: 56,
    gap: s.sm,
    iconSize: 24,
    titleStyle: neo.typography.bodyStrong,
    subtitleStyle: neo.typography.caption,
    valueStyle: neo.typography.body,
  );
}

NeoListGroupStyle _groupDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoListGroupStyle(
    backgroundColor: c.surface,
    borderColor: c.border,
    dividerColor: c.border,
    shadowColor: c.shadow,
    titleColor: c.onBackground,
    shadowOffset: m.shadowOffsetSmall,
    borderWidth: m.borderWidth,
    dividerWidth: m.borderWidthThin,
    radius: m.radius,
    titleGap: neo.spacing.xs,
    titleStyle: neo.typography.label,
    uppercase: true,
  );
}

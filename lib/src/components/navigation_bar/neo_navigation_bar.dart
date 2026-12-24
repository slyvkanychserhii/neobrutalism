import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/navigation_bar/neo_navigation_bar_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// One destination of a [NeoNavigationBar].
@immutable
class NeoNavigationDestination {
  /// Creates a destination.
  const NeoNavigationDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge,
    this.enabled = true,
    this.semanticLabel,
  });

  /// Icon of the destination.
  final IconData icon;

  /// Icon while it is the current destination; [icon] when null.
  final IconData? selectedIcon;

  /// Text under the icon.
  final String label;

  /// A mark in the destination's top end corner, such as a `NeoBadge`
  /// with a count; screen readers read it after the label.
  final Widget? badge;

  /// Whether it can be chosen.
  final bool enabled;

  /// Label for screen readers instead of [label].
  final String? semanticLabel;
}

/// The bar at the bottom of an app's main screens: a thick border on top,
/// three to five destinations side by side, the current one a block of
/// the accent color in a border.
///
/// The destination at [selectedIndex] is the current one. A tap, Enter or
/// Space on one calls [onChanged] with its index; the bar does not change
/// [selectedIndex] itself. Tab and the arrow keys move between them. The
/// bar is disabled when [onChanged] is null; a destination alone with
/// [NeoNavigationDestination.enabled].
///
/// The destinations share the width equally. The bar reaches the bottom
/// and the sides of the screen: it pads its content by the system's
/// insets there (the home indicator, a notch), so place it at the very
/// bottom, out of a `SafeArea`.
///
/// Its look comes from [style], then `NeoThemeData.navigationBar`, then
/// defaults derived from the theme.
class NeoNavigationBar extends StatelessWidget {
  /// Creates a navigation bar.
  const NeoNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
    this.semanticLabel,
    this.style,
    this.enableFeedback = true,
  }) : assert(
         selectedIndex == null || selectedIndex >= 0,
         'selectedIndex must not be negative',
       );

  /// The destinations, from start to end.
  final List<NeoNavigationDestination> destinations;

  /// The index of the current destination; none when null.
  final int? selectedIndex;

  /// Called with the index of a destination when it is chosen; disabled
  /// when null.
  final ValueChanged<int>? onChanged;

  /// Label of the bar for screen readers.
  final String? semanticLabel;

  /// Overrides the theme's navigation bar style.
  final NeoNavigationBarStyle? style;

  /// Whether choosing plays a selection click haptic.
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoNavigationBarStyle>([
      style,
      neo.navigationBar,
      _defaults(neo),
    ]);
    final onChanged = this.onChanged;
    final borderWidth = layers.value((s) => s.borderWidth);
    final insets = MediaQuery.paddingOf(context);
    final spacing = layers.value((s) => s.itemSpacing);

    final children = <Widget>[];
    for (var i = 0; i < destinations.length; i++) {
      if (i > 0) children.add(SizedBox(width: spacing));
      children.add(
        Expanded(
          child: _Destination(
            destination: destinations[i],
            selected: i == selectedIndex,
            onPressed: onChanged != null && destinations[i].enabled
                ? () => onChanged(i)
                : null,
            layers: layers,
            enableFeedback: enableFeedback,
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: layers.value((s) => s.backgroundColor),
        border: borderWidth > 0
            ? Border(
                top: BorderSide(
                  color: layers.value((s) => s.borderColor),
                  width: borderWidth,
                ),
              )
            : null,
      ),
      // Out of the system's insets, then the bar's own padding.
      child: Padding(
        padding: EdgeInsets.only(
          top: borderWidth,
          left: insets.left,
          right: insets.right,
          bottom: insets.bottom,
        ),
        child: Padding(
          padding: layers.value((s) => s.padding),
          child: Semantics(
            role: SemanticsRole.tabBar,
            container: true,
            explicitChildNodes: true,
            label: semanticLabel,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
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
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.destination,
    required this.selected,
    required this.onPressed,
    required this.layers,
    required this.enableFeedback,
  });

  final NeoNavigationDestination destination;
  final bool selected;
  final VoidCallback? onPressed;
  final NeoStyleLayers<NeoNavigationBarStyle> layers;
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final label = destination.label;
    final uppercase = layers.value((s) => s.uppercase);
    return NeoInteraction(
      onPressed: onPressed,
      selected: selected,
      semanticsRole: SemanticsRole.tab,
      enableFeedback: enableFeedback,
      semanticLabel: destination.semanticLabel ?? label,
      builder: (context, states) {
        final foreground = layers.resolve((s) => s.foregroundColor, states);
        final radius = layers.value((s) => s.radius);
        final borderWidth = layers.value((s) => s.itemBorderWidth);
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? destination.selectedIcon ?? destination.icon
                  : destination.icon,
              size: layers.value((s) => s.iconSize),
              color: foreground,
            ),
            SizedBox(height: layers.value((s) => s.gap)),
            Text(
              uppercase ? label.toUpperCase() : label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: layers
                  .value((s) => s.textStyle)
                  .copyWith(color: foreground),
            ),
          ],
        );
        final ring = neo.metrics.focusRingWidth;
        final ringGap = neo.metrics.focusRingGap;
        final inset = layers.value((s) => s.badgeInset);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: layers.value((s) => s.itemMinHeight),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: layers.resolve((s) => s.itemColor, states),
              border: Border.all(
                color: layers.resolve((s) => s.itemBorderColor, states),
                width: borderWidth,
              ),
              borderRadius: radius > 0 ? BorderRadius.circular(radius) : null,
            ),
            child: Padding(
              padding: EdgeInsets.all(borderWidth),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Padding(
                    padding: layers.value((s) => s.itemPadding),
                    child: Center(child: ExcludeSemantics(child: content)),
                  ),
                  // The badge sits in the corner, as far from the top as
                  // from the end side.
                  if (destination.badge case final badge?)
                    PositionedDirectional(top: inset, end: inset, child: badge),
                  // Inside the border: outside, it would lie on the
                  // neighbours and the bar's border.
                  if (states.contains(WidgetState.focused))
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(ringGap),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: layers.resolve(
                                (s) => s.focusColor,
                                states,
                              ),
                              width: ring,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

NeoNavigationBarStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  const clear = Color(0x00000000);
  return NeoNavigationBarStyle(
    backgroundColor: c.surface,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    // The current destination: a block of the accent in a border. Hovered
    // or pressed, the others show the border alone.
    itemColor: WidgetStateProperty.fromMap({
      WidgetState.disabled & WidgetState.selected: c.disabled,
      WidgetState.selected: c.accent,
      WidgetState.any: clear,
    }),
    itemBorderColor: WidgetStateProperty.fromMap({
      WidgetState.disabled & WidgetState.selected: c.onDisabled,
      WidgetState.disabled: clear,
      WidgetState.selected | WidgetState.hovered | WidgetState.pressed:
          c.border,
      WidgetState.any: clear,
    }),
    foregroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.onSurface,
    }),
    // On the current one the ring takes its text color: the focus color
    // can be the accent itself (lime, in the dark theme).
    focusColor: WidgetStateProperty.fromMap({
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.focus,
    }),
    itemBorderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.all(s.xs),
    itemSpacing: s.xxs,
    itemPadding: const EdgeInsets.symmetric(vertical: 3),
    itemMinHeight: 56,
    iconSize: 24,
    gap: 2,
    badgeInset: 2,
    // neo_ui's labels: the display font, condensed and bold.
    textStyle: neo.typography.title.copyWith(
      fontSize: 12,
      height: 1.2,
      letterSpacing: 0.4,
    ),
    uppercase: true,
  );
}

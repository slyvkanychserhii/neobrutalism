import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/tabs/neo_tab_bar_style.dart';

/// One tab of a [NeoTabBar].
@immutable
class NeoTab {
  /// Creates a tab. It needs a [label], an [icon] or both.
  const NeoTab({this.label, this.icon, this.enabled = true, this.semanticLabel})
    : assert(label != null || icon != null, 'A tab needs a label or an icon');

  /// Text of the tab.
  final String? label;

  /// Icon before the label, or alone.
  final IconData? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// Label for screen readers; needed for a tab with only an icon.
  final String? semanticLabel;
}

/// A row of tabs over a line, the current one marked by a thick bar
/// under it: the titles of the pages of a [NeoTabView] or of any content
/// the app switches.
///
/// The tab at [selectedIndex] is the current one. A tap, Enter or Space
/// on a tab calls [onChanged] with its index; the bar does not change
/// [selectedIndex] itself. Tab and the arrow keys move between the tabs.
/// The bar is disabled when [onChanged] is null; a tab alone with
/// [NeoTab.enabled].
///
/// The tabs share the bar's width equally, which must then be bounded;
/// with [scrollable] they take the width of their labels instead, and the
/// bar scrolls sideways to keep the current tab in view.
///
/// Its look comes from [style], then `NeoThemeData.tabBar`, then defaults
/// derived from the theme.
class NeoTabBar extends StatefulWidget {
  /// Creates a tab bar.
  const NeoTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
    this.scrollable = false,
    this.semanticLabel,
    this.style,
    this.enableFeedback = true,
  }) : assert(
         selectedIndex == null || selectedIndex >= 0,
         'selectedIndex must not be negative',
       );

  /// The tabs, from start to end.
  final List<NeoTab> tabs;

  /// The index of the current tab; none when null.
  final int? selectedIndex;

  /// Called with the index of a tab when it is chosen; disabled when null.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs take the width of their labels and the bar scrolls,
  /// instead of sharing its width.
  final bool scrollable;

  /// Label of the bar for screen readers.
  final String? semanticLabel;

  /// Overrides the theme's tab bar style.
  final NeoTabBarStyle? style;

  /// Whether choosing plays a selection click haptic.
  final bool enableFeedback;

  @override
  State<NeoTabBar> createState() => _NeoTabBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('tabs', tabs.length))
      ..add(FlagProperty('scrollable', value: scrollable, ifTrue: 'scrollable'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoTabBarState extends State<NeoTabBar> {
  final GlobalKey _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.scrollable) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(NeoTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scrollable && widget.selectedIndex != oldWidget.selectedIndex) {
      _reveal(animate: true);
    }
  }

  // Scrolls the current tab into view, after the frame lays it out.
  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _currentKey.currentContext;
      if (!mounted || context == null) return;
      final motion = this.context.neo.motion;
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: animate && !reduce ? motion.standard : Duration.zero,
        curve: motion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTabBarStyle>([
      widget.style,
      neo.tabBar,
      _defaults(neo),
    ]);
    final onChanged = widget.onChanged;
    final scrollable = widget.scrollable;

    final tabs = <Widget>[
      for (var i = 0; i < widget.tabs.length; i++)
        _Tab(
          key: i == widget.selectedIndex ? _currentKey : null,
          tab: widget.tabs[i],
          selected: i == widget.selectedIndex,
          onPressed: onChanged != null && widget.tabs[i].enabled
              ? () => onChanged(i)
              : null,
          layers: layers,
          scrollable: scrollable,
          enableFeedback: widget.enableFeedback,
        ),
    ];

    Widget row = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final tab in tabs)
              if (scrollable) tab else Expanded(child: tab),
          ],
        ),
      ),
    );
    if (scrollable) {
      row = SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
    }

    final dividerHeight = layers.value((s) => s.dividerHeight);
    // The line spans the whole bar, under the tabs and their indicators,
    // also where scrolling tabs do not reach.
    return Stack(
      children: [
        if (dividerHeight > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: dividerHeight,
            child: ColoredBox(color: layers.value((s) => s.dividerColor)),
          ),
        // The tabs and their indicators stand on the line, as in neo_ui.
        Padding(
          padding: EdgeInsets.only(bottom: dividerHeight),
          child: row,
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.tab,
    required this.selected,
    required this.onPressed,
    required this.layers,
    required this.scrollable,
    required this.enableFeedback,
    super.key,
  });

  final NeoTab tab;
  final bool selected;
  final VoidCallback? onPressed;
  final NeoStyleLayers<NeoTabBarStyle> layers;
  final bool scrollable;
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final label = tab.label;
    final icon = tab.icon;
    final uppercase = layers.value((s) => s.uppercase);
    final indicatorHeight = layers.value((s) => s.indicatorHeight);
    return NeoInteraction(
      onPressed: onPressed,
      selected: selected,
      semanticsRole: SemanticsRole.tab,
      enableFeedback: enableFeedback,
      semanticLabel: tab.semanticLabel,
      builder: (context, states) {
        final foreground = layers.resolve((s) => s.foregroundColor, states);
        final text = label == null
            ? null
            : Text(
                uppercase ? label.toUpperCase() : label,
                textAlign: TextAlign.center,
                maxLines: scrollable ? 1 : null,
                softWrap: !scrollable,
                style: layers
                    .value((s) => s.textStyle)
                    .copyWith(color: foreground),
              );
        final content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: layers.value((s) => s.iconSize),
                color: foreground,
              ),
            if (icon != null && text != null)
              SizedBox(width: layers.value((s) => s.gap)),
            if (text != null)
              if (scrollable) text else Flexible(child: text),
          ],
        );
        final ring = neo.metrics.focusRingWidth;
        final gap = neo.metrics.focusRingGap;
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: layers.value((s) => s.minHeight),
          ),
          child: ColoredBox(
            color: layers.resolve((s) => s.backgroundColor, states),
            // The tab's size passes to the content, centred in it.
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Padding(
                  padding: layers
                      .value((s) => s.padding)
                      .add(EdgeInsets.only(bottom: indicatorHeight)),
                  child: Center(child: content),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: indicatorHeight,
                  child: ColoredBox(
                    color: layers.resolve((s) => s.indicatorColor, states),
                  ),
                ),
                // The focus ring sits inside the tab, above the indicator:
                // outside, it would lie on the neighbours.
                if (states.contains(WidgetState.focused))
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        gap,
                        gap,
                        gap,
                        gap + indicatorHeight,
                      ),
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
            ),
          ),
        );
      },
    );
  }
}

/// Shows the child at [selectedIndex] of [children], the pages of a
/// [NeoTabBar]. The others keep their state, hidden from the pointer, the
/// focus and screen readers.
class NeoTabView extends StatelessWidget {
  /// Creates a tab view.
  const NeoTabView({
    required this.selectedIndex,
    required this.children,
    super.key,
  });

  /// The index of the page shown.
  final int selectedIndex;

  /// The pages, one per tab.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: math.min(selectedIndex, children.length - 1),
    sizing: StackFit.passthrough,
    children: [
      for (final child in children)
        Semantics(role: SemanticsRole.tabPanel, container: true, child: child),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('selectedIndex', selectedIndex));
  }
}

NeoTabBarStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  const clear = Color(0x00000000);
  // As neo_ui's tabs: titles in the display font, the others muted, the
  // current one on a thick bar over the bar's border line.
  return NeoTabBarStyle(
    // Hovered or pressed, the accent, as a link.
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: clear,
      WidgetState.hovered | WidgetState.pressed: c.accent,
      WidgetState.any: clear,
    }),
    foregroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.hovered | WidgetState.pressed: c.onAccent,
      WidgetState.selected: c.onBackground,
      WidgetState.any: c.onSurfaceMuted,
    }),
    focusColor: WidgetStatePropertyAll(c.focus),
    indicatorColor: WidgetStateProperty.fromMap({
      WidgetState.selected & WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.border,
      WidgetState.any: clear,
    }),
    dividerColor: c.border,
    indicatorHeight: 5,
    dividerHeight: m.borderWidth,
    padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.xs),
    minHeight: 48,
    iconSize: 24,
    gap: s.xs,
    textStyle: neo.typography.title.copyWith(fontSize: 20, height: 1.15),
    uppercase: true,
  );
}

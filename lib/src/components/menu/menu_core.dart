import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

// The menu shared by `NeoSelect` and `NeoAutocomplete`: its placement by
// the field, its panel and the look of its items. Not exported.

/// Places the menu below the box, as wide as it, or above it when the menu
/// does not fit below and there is more room above. Sized as the box, it
/// paints and takes taps outside itself.
class NeoMenuPlacement extends SingleChildRenderObjectWidget {
  /// Places [child] by a box of size [anchor].
  const NeoMenuPlacement({
    required this.anchor,
    required this.gap,
    required this.maxHeight,
    required this.below,
    required this.above,
    required super.child,
    super.key,
  });

  /// The size of the box the menu belongs to.
  final Size anchor;

  /// The space between the box and the menu.
  final double gap;

  /// The most the menu grows to.
  final double maxHeight;

  /// The room below the box, the gap taken out.
  final double below;

  /// The room above the box, the gap taken out.
  final double above;

  @override
  RenderNeoMenuPlacement createRenderObject(BuildContext context) =>
      RenderNeoMenuPlacement(
        anchor: anchor,
        gap: gap,
        maxHeight: maxHeight,
        below: below,
        above: above,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderNeoMenuPlacement renderObject,
  ) {
    renderObject
      ..anchor = anchor
      ..gap = gap
      ..maxHeight = maxHeight
      ..below = below
      ..above = above;
  }
}

/// The render object of [NeoMenuPlacement].
class RenderNeoMenuPlacement extends RenderShiftedBox {
  /// Creates the render object.
  RenderNeoMenuPlacement({
    required Size anchor,
    required double gap,
    required double maxHeight,
    required double below,
    required double above,
  }) : _anchor = anchor,
       _gap = gap,
       _maxHeight = maxHeight,
       _below = below,
       _above = above,
       super(null);

  /// The size of the box the menu belongs to.
  Size get anchor => _anchor;
  Size _anchor;
  set anchor(Size value) {
    if (value == _anchor) return;
    _anchor = value;
    markNeedsLayout();
  }

  /// The space between the box and the menu.
  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  /// The most the menu grows to.
  double get maxHeight => _maxHeight;
  double _maxHeight;
  set maxHeight(double value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  /// The room below the box.
  double get below => _below;
  double _below;
  set below(double value) {
    if (value == _below) return;
    _below = value;
    markNeedsLayout();
  }

  /// The room above the box.
  double get above => _above;
  double _above;
  set above(double value) {
    if (value == _above) return;
    _above = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.constrain(anchor);
    final child = this.child;
    if (child == null) return;
    final room = math.max(below, above);
    child.layout(
      BoxConstraints(
        minWidth: anchor.width,
        maxWidth: anchor.width,
        maxHeight: math.max(0, math.min(maxHeight, room)),
      ),
      parentUsesSize: true,
    );
    final height = child.size.height;
    final up = height > below && above > below;
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      up ? -gap - height : anchor.height + gap,
    );
  }

  // The menu lies outside this box, which has the box's size.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}

/// The panel of a menu: a bordered surface with a hard shadow around
/// [child], scrolling when it is taller than the room it has.
class NeoMenuPanel extends StatelessWidget {
  /// Creates a panel.
  const NeoMenuPanel({
    required this.style,
    required this.child,
    this.controller,
    super.key,
  });

  /// The menu style layers.
  final NeoStyleLayers<NeoMenuStyle> style;

  /// The items, usually a column of [NeoMenuItemView]s.
  final Widget child;

  /// Controller of the scroll view.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final radius = style.value((s) => s.radius);
    return NeoSurface(
      color: style.value((s) => s.backgroundColor),
      borderColor: style.value((s) => s.borderColor),
      shadowColor: style.value((s) => s.shadowColor),
      shadowOffset: style.value((s) => s.shadowOffset),
      borderWidth: style.value((s) => s.borderWidth),
      radius: radius,
      clipBehavior: radius > 0 ? Clip.antiAlias : Clip.hardEdge,
      child: DefaultTextStyle.merge(
        style: style.value((s) => s.textStyle),
        child: SingleChildScrollView(controller: controller, child: child),
      ),
    );
  }
}

/// The look of a menu item for [states]: an optional [icon], the [label]
/// on one line, and a check mark when [chosen].
class NeoMenuItemView extends StatelessWidget {
  /// Creates an item's look.
  const NeoMenuItemView({
    required this.style,
    required this.states,
    required this.label,
    this.icon,
    this.chosen = false,
    super.key,
  });

  /// The menu style layers.
  final NeoStyleLayers<NeoMenuStyle> style;

  /// The item's states.
  final Set<WidgetState> states;

  /// Its text.
  final String label;

  /// An icon before the text.
  final Widget? icon;

  /// Whether it is the chosen item.
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final foreground = style.resolve((s) => s.itemForegroundColor, states);
    final gap = style.value((s) => s.gap);
    return ColoredBox(
      color: style.resolve((s) => s.itemColor, states),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: style.value((s) => s.itemMinHeight),
        ),
        child: Padding(
          padding: style.value((s) => s.itemPadding),
          child: IconTheme.merge(
            data: IconThemeData(
              color: foreground,
              size: style.value((s) => s.iconSize),
            ),
            child: Row(
              children: [
                if (icon case final icon?) ...[icon, SizedBox(width: gap)],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style
                        .value((s) => s.textStyle)
                        .copyWith(color: foreground),
                  ),
                ),
                if (chosen) ...[
                  SizedBox(width: gap),
                  const Icon(NeoIcons.check),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The built-in menu style for [neo].
NeoMenuStyle neoMenuDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  const clear = Color(0x00000000);
  return NeoMenuStyle(
    backgroundColor: c.surface,
    borderColor: c.border,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    // The item under the pointer or the keyboard is marked like a link,
    // the chosen one like a selected chip.
    itemColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: clear,
      WidgetState.hovered | WidgetState.focused | WidgetState.pressed: c.accent,
      WidgetState.selected: c.inverse,
      WidgetState.any: clear,
    }),
    itemForegroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.hovered | WidgetState.focused | WidgetState.pressed:
          c.onAccent,
      WidgetState.selected: c.onInverse,
      WidgetState.any: c.onSurface,
    }),
    borderWidth: m.borderWidth,
    radius: m.radius,
    itemPadding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.xs),
    itemMinHeight: m.minTapTarget,
    maxHeight: 320,
    gap: s.xs,
    iconSize: 24,
    textStyle: neo.typography.body,
  );
}

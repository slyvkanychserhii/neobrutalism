import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/text_field/text_field_defaults.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_outside_tap.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

/// One choice of a [NeoSelect].
@immutable
class NeoSelectItem<T> {
  /// Creates a choice of [value], shown as [label].
  const NeoSelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value [NeoSelect.onChanged] gets when this item is chosen.
  final T value;

  /// The text of the item, in the menu and in the box once chosen.
  final String label;

  /// Widget before [label], usually an icon.
  final Widget? icon;

  /// Whether the item can be chosen.
  final bool enabled;
}

/// A field that opens a menu of [items] to choose one from.
///
/// The box looks and behaves like a `NeoTextField` (label, hint, helper,
/// error and the same `NeoTextFieldStyle`); the menu opens below it, or
/// above when there is more room there, and scrolls when long.
///
/// * A tap, Enter, Space or an arrow key opens the menu; the arrows move
///   between the items, Enter or Space chooses one, Escape closes it.
/// * A tap outside the menu or Tab closes it; a tap outside also takes
///   the focus away. While the page scrolls the menu stays open and moves
///   with the box.
/// * Like a text field, the box shows the focus ring while it has the
///   focus, given by a tap or the keyboard, also after a choice, and while
///   its menu is open.
/// * The select does not change [value] itself: it calls [onChanged] with
///   the chosen item's value. With [onChanged] null it is disabled.
///
/// The menu's look comes from [menuStyle], then `NeoThemeData.menu`, then
/// defaults derived from the theme.
class NeoSelect<T> extends StatefulWidget {
  /// Creates a select.
  const NeoSelect({
    required this.items,
    required this.value,
    required this.onChanged,
    super.key,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.menuStyle,
  });

  /// The choices, in order.
  final List<NeoSelectItem<T>> items;

  /// The value of the chosen item; null, or a value of no item, for none.
  final T? value;

  /// Called with the value of the item chosen; null disables the select.
  final ValueChanged<T>? onChanged;

  /// Text above the box.
  final String? label;

  /// Text in the box while nothing is chosen.
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper]; puts the select in
  /// [WidgetState.error].
  final String? error;

  /// Widget before the chosen item, usually an icon.
  final Widget? prefix;

  /// Label for screen readers when there is no [label].
  final String? semanticLabel;

  /// Focus node of the box; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the theme's text field style for the box.
  final NeoTextFieldStyle? style;

  /// Overrides the theme's menu style.
  final NeoMenuStyle? menuStyle;

  @override
  State<NeoSelect<T>> createState() => _NeoSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('error', error, defaultValue: null));
  }
}

class _NeoSelectState<T> extends State<NeoSelect<T>> {
  final OverlayPortalController _menu = OverlayPortalController();
  final GlobalKey _boxKey = GlobalKey();
  // The menu follows the box, also while the page scrolls.
  final LayerLink _link = LayerLink();
  // Taps on the box and on the menu are not "outside".
  final Object _tapGroup = Object();
  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'Select menu');
  late final _outsideTap = NeoOutsideTap(() {
    if (mounted) _dismiss();
  });
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode(debugLabel: 'Select'));

  bool get _enabled => widget.onChanged != null;

  NeoSelectItem<T>? get _chosen {
    for (final item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(NeoSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_focusChanged);
      _focusNode.addListener(_focusChanged);
    }
    if (!_enabled && _menu.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close(refocus: false);
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_focusChanged);
    _ownFocusNode?.dispose();
    _closing?.cancel();
    _menuScope.dispose();
    super.dispose();
  }

  void _focusChanged() => setState(() {});

  // A tap outside closes the menu and leaves the select, as it leaves a
  // text field. It runs after the tap's own handlers: when the tap moved
  // the focus elsewhere, it stays there.
  void _dismiss() {
    if (_menuScope.hasFocus) {
      // Take the focus to the page, or it would come back to the box
      // when the menu is gone.
      FocusScope.of(context).unfocus();
    } else if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
    _close(refocus: false);
  }

  // Whether the press going on began on a box that had the focus, or
  // an open menu: that press does not show, as on a text field.
  bool? _pressFocused;

  bool _pressed(bool pressed, bool open) {
    if (!pressed) {
      _pressFocused = null;
      return false;
    }
    _pressFocused ??= open || _focusNode.hasFocus;
    return !_pressFocused!;
  }

  void _open() {
    if (!_enabled || _menu.isShowing || widget.items.isEmpty) return;
    setState(_menu.show);
  }

  void _close({bool refocus = true}) {
    if (!_menu.isShowing) return;
    setState(_menu.hide);
    if (refocus) _focusNode.requestFocus();
  }

  // A tap focuses the box, as it does a text field.
  void _toggle() {
    if (_menu.isShowing) return _close();
    _focusNode.requestFocus();
    _open();
  }

  // The menu waits a moment before it goes, so the chosen item shows
  // its press: in a menu that scrolls, a tap only reaches the item when
  // the finger lifts.
  Timer? _closing;

  void _choose(T value) {
    widget.onChanged?.call(value);
    _closing?.cancel();
    _closing = Timer(context.neo.motion.pressHold, () {
      if (mounted) _close();
    });
  }

  // Tab from the menu leaves the select, as from the box.
  void _leave({required bool forward}) {
    _close(refocus: false);
    if (forward) {
      _focusNode.nextFocus();
    } else {
      _focusNode.previousFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTextFieldStyle>([
      widget.style,
      neo.textField,
      neoTextFieldDefaults(neo),
    ]);
    final gap = layers.value((s) => s.gap);
    final open = _menu.isShowing;
    final chosen = _chosen;
    final hint = widget.hint;
    final below = widget.error ?? widget.helper;
    final error = widget.error != null;
    Set<WidgetState> withError(Set<WidgetState> states) => {
      ...states,
      if (error) WidgetState.error,
    };
    final idle = withError({if (!_enabled) WidgetState.disabled});
    // The ring shows, as on a text field, while the box has the focus,
    // however it got it, and while the menu is open.
    Set<WidgetState> focused(Set<WidgetState> states) => {
      ...states,
      if (_enabled && (open || _focusNode.hasFocus)) WidgetState.focused,
    };

    final box = OverlayPortal(
      controller: _menu,
      overlayChildBuilder: (context) => _MenuHost<T>(
        anchorKey: _boxKey,
        link: _link,
        tapGroup: _tapGroup,
        items: widget.items,
        value: widget.value,
        style: NeoStyleLayers<NeoMenuStyle>([
          widget.menuStyle,
          neo.menu,
          _menuDefaults(neo),
        ]),
        scope: _menuScope,
        onChosen: _choose,
        onDismiss: _close,
        onLeave: _leave,
      ),
      child: TapRegion(
        groupId: _tapGroup,
        onTapOutside: _outsideTap.down,
        onTapUpOutside: _outsideTap.up,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): _open,
            const SingleActivator(LogicalKeyboardKey.arrowUp): _open,
          },
          child: NeoInteraction(
            onPressed: _enabled ? _toggle : null,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            expanded: _enabled ? open : null,
            semanticLabel: widget.label ?? widget.semanticLabel,
            semanticValue: chosen?.label,
            semanticHint: [
              if (chosen == null && hint != null) hint,
              ?below,
            ].join('\n'),
            excludeSemantics: true,
            builder: (context, states) =>
                _box(neo, layers, withError(focused(states)), chosen, open),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label case final label?) ...[
          ExcludeSemantics(
            child: Text(
              label,
              style: layers
                  .value((s) => s.labelStyle)
                  .copyWith(color: layers.resolve((s) => s.labelColor, idle)),
            ),
          ),
          SizedBox(height: gap),
        ],
        box,
        if (below != null) ...[
          SizedBox(height: gap),
          ExcludeSemantics(
            child: Text(
              below,
              style: layers
                  .value((s) => s.helperStyle)
                  .copyWith(color: layers.resolve((s) => s.helperColor, idle)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _box(
    NeoThemeData neo,
    NeoStyleLayers<NeoTextFieldStyle> layers,
    Set<WidgetState> states,
    NeoSelectItem<T>? chosen,
    bool open,
  ) {
    Color color(WidgetStateProperty<Color?>? Function(NeoTextFieldStyle) get) =>
        layers.resolve(get, states);
    final borderWidth = layers.value((s) => s.borderWidth);
    final minHeight = layers.value((s) => s.minHeight);
    final iconSize = layers.value((s) => s.iconSize);
    final padding = layers.value((s) => s.padding);
    final foreground = color((s) => s.foregroundColor);
    final textStyle = layers.value((s) => s.textStyle);
    final hint = widget.hint;
    final prefix = widget.prefix ?? chosen?.icon;
    final surface = NeoSurface(
      key: _boxKey,
      focused: states.contains(WidgetState.focused),
      // Pressed into its shadow while held, as a button.
      pressed: _pressed(states.contains(WidgetState.pressed), open),
      color: color((s) => s.backgroundColor),
      foregroundColor: foreground,
      borderColor: color((s) => s.borderColor),
      shadowColor: color((s) => s.shadowColor),
      shadowOffset: layers.resolve((s) => s.shadowOffset, states),
      shadowSpace: layers.resolve((s) => s.shadowOffset, const {}),
      borderWidth: borderWidth,
      radius: layers.value((s) => s.radius),
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            0,
            minHeight - 2 * borderWidth - padding.vertical,
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: color((s) => s.iconColor), size: iconSize),
          child: DefaultTextStyle.merge(
            style: textStyle.copyWith(color: foreground),
            child: Row(
              children: [
                if (prefix != null) ...[
                  prefix,
                  SizedBox(width: neo.spacing.xs),
                ],
                Expanded(
                  child: Text(
                    chosen?.label ?? hint ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: chosen == null
                        ? TextStyle(color: color((s) => s.hintColor))
                        : null,
                  ),
                ),
                SizedBox(width: neo.spacing.xs),
                Icon(
                  open ? NeoIcons.keyboardArrowUp : NeoIcons.keyboardArrowDown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return CompositedTransformTarget(link: _link, child: surface);
  }
}

/// The menu, in the overlay, following the box.
class _MenuHost<T> extends StatelessWidget {
  const _MenuHost({
    required this.anchorKey,
    required this.link,
    required this.tapGroup,
    required this.items,
    required this.value,
    required this.style,
    required this.scope,
    required this.onChosen,
    required this.onDismiss,
    required this.onLeave,
  });

  final GlobalKey anchorKey;
  final LayerLink link;
  final Object tapGroup;
  final List<NeoSelectItem<T>> items;
  final T? value;
  final NeoStyleLayers<NeoMenuStyle> style;
  final FocusScopeNode scope;
  final ValueChanged<T> onChosen;
  final VoidCallback onDismiss;
  final void Function({required bool forward}) onLeave;

  @override
  Widget build(BuildContext context) {
    final anchorBox = anchorKey.currentContext?.findRenderObject();
    final overlayBox = Overlay.of(context).context.findRenderObject();
    if (anchorBox is! RenderBox ||
        overlayBox is! RenderBox ||
        !anchorBox.hasSize ||
        !overlayBox.hasSize) {
      return const SizedBox.shrink();
    }
    // The room around the box when the menu opens decides its side and
    // its height; then it follows the box, as the page scrolls too.
    final top = anchorBox.localToGlobal(Offset.zero, ancestor: overlayBox).dy;
    final media = MediaQuery.of(context);
    final margin = media.padding + media.viewInsets;
    final gap = style.value((s) => s.gap);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        child: _MenuPlacement(
          anchor: Size.copy(anchorBox.size),
          gap: gap,
          maxHeight: style.value((s) => s.maxHeight),
          below:
              overlayBox.size.height -
              margin.bottom -
              top -
              anchorBox.size.height -
              gap,
          above: top - gap - margin.top,
          child: TapRegion(
            groupId: tapGroup,
            child: _Menu<T>(
              items: items,
              value: value,
              style: style,
              scope: scope,
              onChosen: onChosen,
              onDismiss: onDismiss,
              onLeave: onLeave,
            ),
          ),
        ),
      ),
    );
  }
}

/// Places the menu below the box, as wide as it, or above it when the menu
/// does not fit below and there is more room above. Sized as the box, it
/// paints and takes taps outside itself.
class _MenuPlacement extends SingleChildRenderObjectWidget {
  const _MenuPlacement({
    required this.anchor,
    required this.gap,
    required this.maxHeight,
    required this.below,
    required this.above,
    required super.child,
  });

  final Size anchor;
  final double gap;
  final double maxHeight;
  final double below;
  final double above;

  @override
  _RenderMenuPlacement createRenderObject(BuildContext context) =>
      _RenderMenuPlacement(
        anchor: anchor,
        gap: gap,
        maxHeight: maxHeight,
        below: below,
        above: above,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMenuPlacement renderObject,
  ) {
    renderObject
      ..anchor = anchor
      ..gap = gap
      ..maxHeight = maxHeight
      ..below = below
      ..above = above;
  }
}

class _RenderMenuPlacement extends RenderShiftedBox {
  _RenderMenuPlacement({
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

  Size get anchor => _anchor;
  Size _anchor;
  set anchor(Size value) {
    if (value == _anchor) return;
    _anchor = value;
    markNeedsLayout();
  }

  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double get maxHeight => _maxHeight;
  double _maxHeight;
  set maxHeight(double value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  double get below => _below;
  double _below;
  set below(double value) {
    if (value == _below) return;
    _below = value;
    markNeedsLayout();
  }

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

class _Menu<T> extends StatefulWidget {
  const _Menu({
    required this.items,
    required this.value,
    required this.style,
    required this.scope,
    required this.onChosen,
    required this.onDismiss,
    required this.onLeave,
  });

  final List<NeoSelectItem<T>> items;
  final T? value;
  final NeoStyleLayers<NeoMenuStyle> style;
  final FocusScopeNode scope;
  final ValueChanged<T> onChosen;
  final VoidCallback onDismiss;
  final void Function({required bool forward}) onLeave;

  @override
  State<_Menu<T>> createState() => _MenuState<T>();
}

class _MenuState<T> extends State<_Menu<T>> {
  final GlobalKey _startKey = GlobalKey();

  // The item to start on: the chosen one, else the first enabled. Fixed
  // when the menu opens: a choice must not move the start's key, which
  // would rebuild the pressed item and lose its press.
  late final int _start = () {
    final items = widget.items;
    final chosen = items.indexWhere(
      (i) => i.enabled && i.value == widget.value,
    );
    return chosen >= 0 ? chosen : items.indexWhere((i) => i.enabled);
  }();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _startKey.currentContext;
      if (!mounted || context == null) return;
      Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final borderWidth = style.value((s) => s.borderWidth);
    final radius = style.value((s) => s.radius);
    final iconSize = style.value((s) => s.iconSize);
    final gap = style.value((s) => s.gap);
    final padding = style.value((s) => s.itemPadding);
    final minHeight = style.value((s) => s.itemMinHeight);
    final textStyle = style.value((s) => s.textStyle);
    final start = _start;

    Widget item(int index) {
      final item = widget.items[index];
      final chosen = item.value == widget.value;
      return NeoInteraction(
        key: index == start ? _startKey : null,
        autofocus: index == start,
        selected: chosen,
        onPressed: item.enabled ? () => widget.onChosen(item.value) : null,
        semanticLabel: item.label,
        excludeSemantics: true,
        builder: (context, states) {
          final foreground = style.resolve(
            (s) => s.itemForegroundColor,
            states,
          );
          return ColoredBox(
            color: style.resolve((s) => s.itemColor, states),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: padding,
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground, size: iconSize),
                  child: Row(
                    children: [
                      if (item.icon case final icon?) ...[
                        icon,
                        SizedBox(width: gap),
                      ],
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(color: foreground),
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
        },
      );
    }

    return FocusScope(
      node: widget.scope,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
            TraversalDirection.down,
          ),
          SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
            TraversalDirection.up,
          ),
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.tab, shift: true):
              PreviousFocusIntent(),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) => widget.onDismiss(),
            ),
            NextFocusIntent: CallbackAction<NextFocusIntent>(
              onInvoke: (_) => widget.onLeave(forward: true),
            ),
            PreviousFocusIntent: CallbackAction<PreviousFocusIntent>(
              onInvoke: (_) => widget.onLeave(forward: false),
            ),
          },
          child: NeoSurface(
            color: style.value((s) => s.backgroundColor),
            borderColor: style.value((s) => s.borderColor),
            shadowColor: style.value((s) => s.shadowColor),
            shadowOffset: style.value((s) => s.shadowOffset),
            borderWidth: borderWidth,
            radius: radius,
            clipBehavior: radius > 0 ? Clip.antiAlias : Clip.hardEdge,
            child: DefaultTextStyle.merge(
              style: textStyle,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.items.length; i++) item(i),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

NeoMenuStyle _menuDefaults(NeoThemeData neo) {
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

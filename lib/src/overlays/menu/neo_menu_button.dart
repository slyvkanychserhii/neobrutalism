import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/overlays/popover/neo_anchored.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// One entry of a [NeoMenuButton].
@immutable
class NeoMenuItem<T> {
  /// Creates a menu entry.
  const NeoMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  /// The value [NeoMenuButton.onSelected] gets when it is chosen.
  final T value;

  /// Text of the entry.
  final String label;

  /// An icon before the text.
  final IconData? icon;

  /// Whether it does something that cannot be undone: its icon takes the
  /// danger color, its text stays readable.
  final bool destructive;

  /// Whether it can be chosen.
  final bool enabled;
}

/// An icon button, three dots by default, that opens a menu of [items]
/// under it, aligned to its end, as neo_ui's menu button; above it when
/// there is no room below.
///
/// Choosing an entry closes the menu and calls [onSelected] with its
/// value. A tap outside, the back button or Escape closes it with nothing
/// chosen. The menu takes the focus while open, on its first entry when
/// it is opened by the keyboard; the arrow keys move between the entries.
/// It looks like the menu of `NeoSelect`, from [menuStyle], then
/// `NeoThemeData.menu`.
class NeoMenuButton<T> extends StatelessWidget {
  /// Creates a menu button.
  const NeoMenuButton({
    required this.items,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
    this.icon = NeoIcons.moreVert,
    this.enabled = true,
    this.menuStyle,
  });

  /// The entries, from top to bottom.
  final List<NeoMenuItem<T>> items;

  /// Called with the value of the chosen entry.
  final ValueChanged<T> onSelected;

  /// Label of the button for screen readers.
  final String semanticLabel;

  /// The button's icon.
  final IconData icon;

  /// Whether the button can open the menu.
  final bool enabled;

  /// Overrides the theme's menu style for the menu.
  final NeoMenuStyle? menuStyle;

  Future<void> _open(BuildContext context) async {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoMenuStyle>([
      menuStyle,
      neo.menu,
      neoMenuDefaults(neo),
    ]);
    final picked = await showNeoAnchored<_Picked<T>>(
      context: context,
      alignEnd: true,
      minWidth: 180,
      maxWidth: 300,
      maxHeight: layers.value((s) => s.maxHeight),
      gap: layers.value((s) => s.gap),
      builder: (context) => _MenuPage<T>(items: items, style: menuStyle),
    );
    if (picked != null) onSelected(picked.value);
  }

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => NeoIconButton(
      icon: Icon(icon),
      semanticLabel: semanticLabel,
      onPressed: enabled && items.isNotEmpty ? () => _open(context) : null,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// The chosen value, so that a null value can be told from no choice.
class _Picked<T> {
  const _Picked(this.value);

  final T value;
}

class _MenuPage<T> extends StatelessWidget {
  const _MenuPage({required this.items, required this.style});

  final List<NeoMenuItem<T>> items;
  final NeoMenuStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoMenuStyle>([
      style,
      neo.menu,
      neoMenuDefaults(neo),
    ]);
    final first = items.indexWhere((i) => i.enabled);
    final danger = neo.colors.dangerText;
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
          TraversalDirection.down,
        ),
        SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
          TraversalDirection.up,
        ),
      },
      child: FocusTraversalGroup(
        child: IntrinsicWidth(
          stepWidth: 8,
          child: NeoMenuPanel(
            style: layers,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++)
                  _entry(context, layers, items[i], i == first, danger),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    NeoStyleLayers<NeoMenuStyle> layers,
    NeoMenuItem<T> item,
    bool autofocus,
    Color danger,
  ) {
    final icon = item.icon;
    return NeoInteraction(
      autofocus: autofocus,
      onPressed: item.enabled
          ? () => Navigator.of(context).pop(_Picked<T>(item.value))
          : null,
      semanticLabel: item.label,
      excludeSemantics: true,
      builder: (context, states) {
        final quiet =
            !states.contains(WidgetState.disabled) &&
            !states.contains(WidgetState.hovered) &&
            !states.contains(WidgetState.focused) &&
            !states.contains(WidgetState.pressed);
        return NeoMenuItemView(
          style: layers,
          states: states,
          label: item.label,
          icon: icon == null
              ? null
              // A destructive entry's icon is red while the entry rests;
              // marked, it takes the mark's text color as the label.
              : Icon(icon, color: item.destructive && quiet ? danger : null),
        );
      },
    );
  }
}

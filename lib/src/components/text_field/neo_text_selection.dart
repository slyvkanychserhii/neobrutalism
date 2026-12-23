import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// Selection handles for touch screens: squares hanging below the ends of
/// the selection, with a corner at the end they move, and one under a lone
/// cursor.
///
/// Only the handles: the context menu comes from `contextMenuBuilder`
/// (see [NeoTextSelectionToolbar]), as [TextSelectionHandleControls]
/// expects.
@immutable
class NeoTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  /// Creates the handles.
  NeoTextSelectionControls({
    required this.color,
    required this.borderColor,
    this.borderWidth = 2,
    this.size = 18,
  });

  /// Fill of a handle.
  final Color color;

  /// Color of a handle's border.
  final Color borderColor;

  /// Width of a handle's border.
  final double borderWidth;

  /// Width and height of a handle.
  final double size;

  // Equal controls keep a field's selection overlay: `EditableText` rebuilds
  // it, hiding the handles, whenever its controls change.
  @override
  bool operator ==(Object other) =>
      other is NeoTextSelectionControls &&
      other.color == color &&
      other.borderColor == borderColor &&
      other.borderWidth == borderWidth &&
      other.size == size;

  @override
  int get hashCode => Object.hash(color, borderColor, borderWidth, size);

  @override
  Size getHandleSize(double textLineHeight) => Size.square(size);

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final handle = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
      ),
    );
    if (onTap == null) return handle;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: handle,
    );
  }

  /// The point of the handle that sits on the end of the selection, at the
  /// bottom of the line: the top right corner of a start handle, the top
  /// left corner of an end handle, the middle of the top of a cursor
  /// handle.
  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        TextSelectionHandleType.left => Offset(size, 0),
        TextSelectionHandleType.right => Offset.zero,
        TextSelectionHandleType.collapsed => Offset(size / 2, 0),
      };
}

/// The context menu of a text field: a bordered row of text buttons
/// (cut, copy, paste, select all...) above the selection, or below it when
/// there is no room.
///
/// Labels come from [WidgetsLocalizations]; items it has no label for,
/// such as live text input, are left out unless they carry their own.
class NeoTextSelectionToolbar extends StatelessWidget {
  /// Creates the menu.
  const NeoTextSelectionToolbar({
    required this.anchors,
    required this.buttonItems,
    super.key,
  });

  /// Where the selection is, from `EditableTextState.contextMenuAnchors`.
  final TextSelectionToolbarAnchors anchors;

  /// The actions, from `EditableTextState.contextMenuButtonItems`.
  final List<ContextMenuButtonItem> buttonItems;

  /// Space between the menu and the edges of the screen.
  static const double screenMargin = 8;

  /// Space between the menu and the selection: enough to clear the padding
  /// and border of a field, so the menu does not sit on its box.
  static const double gap = 20;

  /// The label of [item] for [localizations], or null when there is none.
  static String? labelOf(
    ContextMenuButtonItem item,
    WidgetsLocalizations localizations,
  ) {
    if (item.label != null) return item.label;
    return switch (item.type) {
      ContextMenuButtonType.cut => localizations.cutButtonLabel,
      ContextMenuButtonType.copy => localizations.copyButtonLabel,
      ContextMenuButtonType.paste => localizations.pasteButtonLabel,
      ContextMenuButtonType.selectAll => localizations.selectAllButtonLabel,
      ContextMenuButtonType.lookUp => localizations.lookUpButtonLabel,
      ContextMenuButtonType.searchWeb => localizations.searchWebButtonLabel,
      ContextMenuButtonType.share => localizations.shareButtonLabel,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final localizations = WidgetsLocalizations.of(context);
    final items = [
      for (final item in buttonItems)
        if (labelOf(item, localizations) case final label?) (item, label),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    final neo = context.neo;
    final c = neo.colors;
    final m = neo.metrics;
    final top = MediaQuery.paddingOf(context).top + screenMargin;
    final origin = Offset(screenMargin, top);
    // Below the selection the menu clears a handle too.
    final below =
        (anchors.secondaryAnchor ?? anchors.primaryAnchor) +
        const Offset(0, gap + 18);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        screenMargin,
        top,
        screenMargin,
        screenMargin,
      ),
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: anchors.primaryAnchor - const Offset(0, gap) - origin,
          anchorBelow: below - origin,
        ),
        child: NeoSurface(
          color: c.surface,
          borderColor: c.border,
          shadowColor: c.shadow,
          shadowOffset: m.shadowOffsetSmall,
          borderWidth: m.borderWidth,
          radius: m.radius,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0)
                      SizedBox(
                        width: m.borderWidthThin,
                        child: ColoredBox(color: c.border),
                      ),
                    _ToolbarButton(label: items[i].$2, item: items[i].$1),
                  ],
                ],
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
    properties.add(
      IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({required this.label, required this.item});

  final String label;
  final ContextMenuButtonItem item;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    final s = neo.spacing;
    return NeoInteraction(
      onPressed: item.onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states) {
        final active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused);
        return ColoredBox(
          color: active ? c.inverse : c.surface,
          child: ConstrainedBox(
            // With the border, at least the minimum tap target high.
            constraints: BoxConstraints(
              minHeight: neo.metrics.minTapTarget - 2 * neo.metrics.borderWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: s.sm),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  style: neo.typography.label.copyWith(
                    color: active ? c.onInverse : c.onSurface,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The menu items `neoContextMenuBuilder` keeps: cut, copy, paste and
/// select all, and translate (see [neoIsTranslateAction]). Look up, search,
/// share, live text and the other text actions of apps are left out.
const Set<ContextMenuButtonType> neoBasicContextMenuTypes = {
  ContextMenuButtonType.cut,
  ContextMenuButtonType.copy,
  ContextMenuButtonType.paste,
  ContextMenuButtonType.selectAll,
};

/// Whether a text action of an Android app (`ACTION_PROCESS_TEXT`), as
/// Flutter lists them, is the one translate item the menu keeps: Google
/// Translate's, known by its id, the class of the app's activity. Other
/// translators (DeepL, Papago, ...) are left out, as are all other apps.
bool neoIsTranslateAction(ProcessTextAction action) =>
    action.id.startsWith('com.google.android.apps.translate.');

/// Builds the menu for `EditableText.contextMenuBuilder` with the basic
/// items only (see [neoBasicContextMenuTypes]): [NeoTextSelectionToolbar],
/// or the system menu where the platform has one (iOS 16 and later), which
/// can paste without asking for permission.
///
/// [translateLabels] are the labels of the items that translate, which
/// Flutter gives no other mark: those of the [neoIsTranslateAction]
/// actions. The system menu of iOS has no such item.
Widget neoContextMenuBuilder(
  BuildContext context,
  EditableTextState editableTextState, {
  Set<String> translateLabels = const {},
}) {
  if (SystemContextMenu.isSupported(context)) {
    final e = editableTextState;
    return SystemContextMenu.editableText(
      editableTextState: e,
      items: [
        if (e.cutEnabled) const IOSSystemContextMenuItemCut(),
        if (e.copyEnabled) const IOSSystemContextMenuItemCopy(),
        if (e.pasteEnabled) const IOSSystemContextMenuItemPaste(),
        if (e.selectAllEnabled) const IOSSystemContextMenuItemSelectAll(),
      ],
    );
  }
  return NeoTextSelectionToolbar(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: [
      for (final item in editableTextState.contextMenuButtonItems)
        if (neoBasicContextMenuTypes.contains(item.type) ||
            (item.type == ContextMenuButtonType.custom &&
                translateLabels.contains(item.label)))
          item,
    ],
  );
}

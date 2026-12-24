import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';
import 'package:neobrutalism/src/overlays/popover/neo_anchored.dart';
import 'package:neobrutalism/src/overlays/sheet/neo_bottom_sheet.dart';
import 'package:neobrutalism/src/overlays/sheet/picker_sheet_header.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// Shows a picker's [builder] as [presentation] says: in a bottom sheet
/// under a head with [title] and a close button labelled [closeLabel],
/// [headerGap] above the picker; or in a dropdown anchored to the box of
/// [context], at least [minWidth] wide, on a panel like a select's menu.
Future<T?> showNeoPicker<T>({
  required BuildContext context,
  required NeoPickerPresentation presentation,
  required WidgetBuilder builder,
  required String? title,
  required String closeLabel,
  required double minWidth,
  required double headerGap,
}) {
  switch (presentation) {
    case NeoPickerPresentation.sheet:
      return showNeoBottomSheet<T>(
        context: context,
        builder: (context) => NeoBottomSheet(
          semanticLabel: title,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeoPickerSheetHeader(title: title, closeLabel: closeLabel),
              SizedBox(height: headerGap),
              builder(context),
            ],
          ),
        ),
      );
    case NeoPickerPresentation.dropdown:
      final neo = context.neo;
      final layers = NeoStyleLayers<NeoMenuStyle>([
        neo.menu,
        neoMenuDefaults(neo),
      ]);
      return showNeoAnchored<T>(
        context: context,
        // As wide as the box, or [minWidth] where it is narrower.
        matchWidth: true,
        minWidth: minWidth,
        maxWidth: minWidth,
        gap: layers.value((s) => s.gap),
        builder: (context) => Semantics(
          label: title,
          child: NeoMenuPanel(
            style: layers,
            child: Padding(
              padding: EdgeInsets.all(neo.spacing.sm),
              child: builder(context),
            ),
          ),
        ),
      );
  }
}

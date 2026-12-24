import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// The head of a picker's sheet, as neo_ui's: the title in capitals and a
/// button that closes the sheet with nothing picked.
class NeoPickerSheetHeader extends StatelessWidget {
  /// Creates the head of a picker's sheet.
  const NeoPickerSheetHeader({
    required this.title,
    required this.closeLabel,
    super.key,
  });

  /// The title; null for none.
  final String? title;

  /// Label, for screen readers, of the close button.
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final title = this.title;
    return Row(
      children: [
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: Text(
                    title.toUpperCase(),
                    style: neo.typography.headline.copyWith(
                      fontSize: 24,
                      color: neo.colors.onBackground,
                    ),
                  ),
                ),
        ),
        SizedBox(width: neo.spacing.sm),
        NeoIconButton(
          icon: const Icon(NeoIcons.close),
          semanticLabel: closeLabel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

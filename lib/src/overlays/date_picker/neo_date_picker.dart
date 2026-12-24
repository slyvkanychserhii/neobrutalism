import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/calendar/neo_calendar.dart';
import 'package:neobrutalism/src/components/picker_field/neo_picker_field.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/overlays/popover/neo_anchored.dart';
import 'package:neobrutalism/src/overlays/popover/neo_picker_route.dart';
import 'package:neobrutalism/src/theme/calendar/neo_calendar_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

/// Opens a [NeoCalendar] to pick a day, as neo_ui's date field does.
///
/// It shows the month of [initialDate], marked as chosen, else of today.
/// Days before [firstDate] or after [lastDate] cannot be picked. A tap on
/// a day closes the picker with it, at midnight; closing it otherwise
/// gives null. [presentation] shows it in a bottom sheet headed by
/// [title], or in a dropdown under [context]'s box. The names come from
/// [labels].
/// The days take the focus, so the keyboard can pick at once.
Future<DateTime?> showNeoDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? today,
  String? title,
  NeoCalendarLabels labels = const NeoCalendarLabels(),
  NeoCalendarStyle? style,
  NeoPickerPresentation presentation = NeoPickerPresentation.sheet,
}) => showNeoPicker<DateTime>(
  context: context,
  presentation: presentation,
  title: title,
  closeLabel: labels.close,
  // Seven days of the least tap size, and the panel's padding.
  minWidth: 7 * 44 + 6 * 4 + 2 * 12 + 2 * 3,
  headerGap: context.neo.spacing.sm,
  builder: (context) => NeoCalendar(
    value: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    today: today,
    labels: labels,
    autofocus: true,
    style: style,
    onChanged: (day) => Navigator.of(context).pop(day),
  ),
);

/// A field for a date, as neo_ui's date field: pressed, it opens
/// [showNeoDatePicker].
///
/// It shows [value] with [labels]' [NeoCalendarLabels.formatDate]
/// ("March 5, 2026"), or [format]'s text for it; [hint] while it is null.
/// A null [onChanged] disables it. Days before [firstDate] or after
/// [lastDate] cannot be picked. See [NeoPickerField] for the box. The
/// calendar opens in a bottom sheet headed by [label], or, with
/// [presentation], in a dropdown under the box.
class NeoDateField extends StatefulWidget {
  /// Creates a date field.
  const NeoDateField({
    required this.value,
    required this.onChanged,
    super.key,
    this.presentation = NeoPickerPresentation.sheet,
    this.firstDate,
    this.lastDate,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.format,
    this.labels = const NeoCalendarLabels(),
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.calendarStyle,
  });

  /// The date shown; null for none.
  final DateTime? value;

  /// Called with the day picked, at midnight; null disables the field.
  final ValueChanged<DateTime>? onChanged;

  /// Whether the picker opens in a bottom sheet or in a dropdown under
  /// the box.
  final NeoPickerPresentation presentation;

  /// The first day that can be picked; null for no limit.
  final DateTime? firstDate;

  /// The last day that can be picked; null for no limit.
  final DateTime? lastDate;

  /// Text above the box, and the sheet's title.
  final String? label;

  /// Text in the box while there is no [value].
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper].
  final String? error;

  /// The text for a date, in place of [labels]' format.
  final String Function(DateTime value)? format;

  /// The calendar's names, and the date's format.
  final NeoCalendarLabels labels;

  /// Label for screen readers when there is no [label]; the sheet's title.
  final String? semanticLabel;

  /// Focus node of the box; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the theme's text field style for the box.
  final NeoTextFieldStyle? style;

  /// Overrides the theme's calendar style for the sheet.
  final NeoCalendarStyle? calendarStyle;

  @override
  State<NeoDateField> createState() => _NeoDateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoDateFieldState extends State<NeoDateField> {
  final GlobalKey _box = GlobalKey();
  // The picker is showing: the box keeps its focus ring.
  bool _open = false;

  // The dropdown hangs from the box, without the label and the texts.
  BuildContext get _anchor =>
      widget.presentation == NeoPickerPresentation.dropdown
      ? _box.currentContext ?? context
      : context;

  Future<void> _pick() async {
    final w = widget;
    setState(() => _open = true);
    final picked = await showNeoDatePicker(
      context: _anchor,
      initialDate: w.value,
      firstDate: w.firstDate,
      lastDate: w.lastDate,
      title: w.label ?? w.semanticLabel,
      labels: w.labels,
      style: w.calendarStyle,
      presentation: w.presentation,
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final value = w.value;
    return NeoPickerField(
      text: value == null
          ? null
          : w.format?.call(value) ?? w.labels.formatDate(value),
      icon: const Icon(NeoIcons.calendarToday),
      onPressed: w.onChanged == null ? null : _pick,
      label: w.label,
      hint: w.hint,
      helper: w.helper,
      error: w.error,
      semanticLabel: w.semanticLabel,
      focusNode: w.focusNode,
      autofocus: w.autofocus,
      style: w.style,
      boxKey: _box,
      open: _open,
    );
  }
}

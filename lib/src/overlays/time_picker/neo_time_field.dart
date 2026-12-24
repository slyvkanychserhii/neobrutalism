import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/picker_field/neo_picker_field.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/foundation/neo_time.dart';
import 'package:neobrutalism/src/overlays/popover/neo_anchored.dart';
import 'package:neobrutalism/src/overlays/time_picker/neo_time_picker.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';
import 'package:neobrutalism/src/theme/time_picker/neo_time_picker_style.dart';

/// A field for a time of day, as neo_ui's time field: pressed, it opens
/// [showNeoTimePicker] with a wheel for each of [units].
///
/// It shows [value] on the 24-hour clock (`14:05`, with the seconds when
/// [units] has them), or [format]'s text for it; [hint] while it is null.
/// A null [onChanged] disables it. See [NeoPickerField] for the box, and
/// [showNeoTimePicker] for [units], [minuteStep] and [secondStep]. The
/// wheels open in a bottom sheet headed by [label], or, with
/// [presentation], in a dropdown under the box.
class NeoTimeField extends StatefulWidget {
  /// Creates a time field.
  const NeoTimeField({
    required this.value,
    required this.onChanged,
    super.key,
    this.presentation = NeoPickerPresentation.sheet,
    this.units = const {NeoTimeUnit.hours, NeoTimeUnit.minutes},
    this.minuteStep = 1,
    this.secondStep = 1,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.format,
    this.labels = const NeoTimePickerLabels(),
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.pickerStyle,
  });

  /// The time shown; null for none.
  final NeoTimeOfDay? value;

  /// Called with the time picked; null disables the field.
  final ValueChanged<NeoTimeOfDay>? onChanged;

  /// Whether the picker opens in a bottom sheet or in a dropdown under
  /// the box.
  final NeoPickerPresentation presentation;

  /// The units with a wheel: the hours, and the minutes and seconds after
  /// them if wanted.
  final Set<NeoTimeUnit> units;

  /// Step of the minutes wheel; it must divide 60.
  final int minuteStep;

  /// Step of the seconds wheel; it must divide 60.
  final int secondStep;

  /// Text above the box, and the sheet's title.
  final String? label;

  /// Text in the box while there is no [value].
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper].
  final String? error;

  /// The text for a time, in place of the 24-hour clock.
  final String Function(NeoTimeOfDay value)? format;

  /// The picker's texts.
  final NeoTimePickerLabels labels;

  /// Label for screen readers when there is no [label]; the sheet's title.
  final String? semanticLabel;

  /// Focus node of the box; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the theme's text field style for the box.
  final NeoTextFieldStyle? style;

  /// Overrides the theme's style for the picker's wheels.
  final NeoTimePickerStyle? pickerStyle;

  @override
  State<NeoTimeField> createState() => _NeoTimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NeoTimeOfDay>('value', value))
      ..add(IterableProperty<NeoTimeUnit>('units', units))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoTimeFieldState extends State<NeoTimeField> {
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
    final picked = await showNeoTimePicker(
      context: _anchor,
      initialTime: w.value ?? NeoTimeOfDay.now().replacing(second: 0),
      units: w.units,
      minuteStep: w.minuteStep,
      secondStep: w.secondStep,
      title: w.label ?? w.semanticLabel,
      labels: w.labels,
      style: w.pickerStyle,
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
          : w.format?.call(value) ??
                value.format(seconds: w.units.contains(NeoTimeUnit.seconds)),
      icon: const Icon(NeoIcons.schedule),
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

/// A field for a duration, as for a timer: pressed, it opens
/// [showNeoDurationPicker] with a wheel for each of [units].
///
/// It shows [value] with the units' short names, those at zero left out
/// ("1 h 30 min", "25 min"), or
/// [format]'s text for it; [hint] while it is null. A null [onChanged]
/// disables it. See [NeoPickerField] for the box, and
/// [showNeoDurationPicker] for [units], [max], [minuteStep] and
/// [secondStep]. The wheels open in a bottom sheet headed by [label],
/// or, with [presentation], in a dropdown under the box.
class NeoDurationField extends StatefulWidget {
  /// Creates a duration field.
  const NeoDurationField({
    required this.value,
    required this.onChanged,
    super.key,
    this.presentation = NeoPickerPresentation.sheet,
    this.units = const {
      NeoTimeUnit.hours,
      NeoTimeUnit.minutes,
      NeoTimeUnit.seconds,
    },
    this.max = neoDefaultMaxDuration,
    this.minuteStep = 1,
    this.secondStep = 1,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.format,
    this.labels = const NeoTimePickerLabels(),
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.pickerStyle,
  });

  /// The duration shown; null for none.
  final Duration? value;

  /// Called with the duration picked; null disables the field.
  final ValueChanged<Duration>? onChanged;

  /// Whether the picker opens in a bottom sheet or in a dropdown under
  /// the box.
  final NeoPickerPresentation presentation;

  /// The units with a wheel: any of the hours, minutes and seconds that
  /// follow one another.
  final Set<NeoTimeUnit> units;

  /// The longest duration offered.
  final Duration max;

  /// Step of the minutes wheel; it must divide 60.
  final int minuteStep;

  /// Step of the seconds wheel; it must divide 60.
  final int secondStep;

  /// Text above the box, and the sheet's title.
  final String? label;

  /// Text in the box while there is no [value].
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper].
  final String? error;

  /// The text for a duration, in place of the units' short names.
  final String Function(Duration value)? format;

  /// The picker's texts, and the units' short names.
  final NeoTimePickerLabels labels;

  /// Label for screen readers when there is no [label]; the sheet's title.
  final String? semanticLabel;

  /// Focus node of the box; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the theme's text field style for the box.
  final NeoTextFieldStyle? style;

  /// Overrides the theme's style for the picker's wheels.
  final NeoTimePickerStyle? pickerStyle;

  @override
  State<NeoDurationField> createState() => _NeoDurationFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('value', value))
      ..add(IterableProperty<NeoTimeUnit>('units', units))
      ..add(DiagnosticsProperty<Duration>('max', max))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoDurationFieldState extends State<NeoDurationField> {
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
    final picked = await showNeoDurationPicker(
      context: _anchor,
      initialDuration: w.value ?? Duration.zero,
      units: w.units,
      max: w.max,
      minuteStep: w.minuteStep,
      secondStep: w.secondStep,
      title: w.label ?? w.semanticLabel,
      labels: w.labels,
      style: w.pickerStyle,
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
          : w.format?.call(value) ??
                neoFormatDuration(value, w.units, labels: w.labels),
      icon: const Icon(NeoIcons.timer),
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

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/picker_field/neo_picker_field.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/foundation/neo_time.dart';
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
/// sheet is headed by [label].
class NeoTimeField extends StatelessWidget {
  /// Creates a time field.
  const NeoTimeField({
    required this.value,
    required this.onChanged,
    super.key,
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

  Future<void> _pick(BuildContext context) async {
    final now = NeoTimeOfDay.now();
    final picked = await showNeoTimePicker(
      context: context,
      initialTime: value ?? now.replacing(second: 0),
      units: units,
      minuteStep: minuteStep,
      secondStep: secondStep,
      title: label ?? semanticLabel,
      labels: labels,
      style: pickerStyle,
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final onChanged = this.onChanged;
    return NeoPickerField(
      text: value == null
          ? null
          : format?.call(value) ??
                value.format(seconds: units.contains(NeoTimeUnit.seconds)),
      icon: const Icon(NeoIcons.schedule),
      onPressed: onChanged == null ? null : () => _pick(context),
      label: label,
      hint: hint,
      helper: helper,
      error: error,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
    );
  }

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

/// A field for a duration, as for a timer: pressed, it opens
/// [showNeoDurationPicker] with a wheel for each of [units].
///
/// It shows [value] with the units' short names, those at zero left out
/// ("1 h 30 min", "25 min"), or
/// [format]'s text for it; [hint] while it is null. A null [onChanged]
/// disables it. See [NeoPickerField] for the box, and
/// [showNeoDurationPicker] for [units], [max], [minuteStep] and
/// [secondStep]. The sheet is headed by [label].
class NeoDurationField extends StatelessWidget {
  /// Creates a duration field.
  const NeoDurationField({
    required this.value,
    required this.onChanged,
    super.key,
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

  Future<void> _pick(BuildContext context) async {
    final picked = await showNeoDurationPicker(
      context: context,
      initialDuration: value ?? Duration.zero,
      units: units,
      max: max,
      minuteStep: minuteStep,
      secondStep: secondStep,
      title: label ?? semanticLabel,
      labels: labels,
      style: pickerStyle,
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final onChanged = this.onChanged;
    return NeoPickerField(
      text: value == null
          ? null
          : format?.call(value) ??
                neoFormatDuration(value, units, labels: labels),
      icon: const Icon(NeoIcons.timer),
      onPressed: onChanged == null ? null : () => _pick(context),
      label: label,
      hint: hint,
      helper: helper,
      error: error,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
    );
  }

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

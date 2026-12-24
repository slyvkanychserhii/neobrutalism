import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_button.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/foundation/neo_time.dart';
import 'package:neobrutalism/src/overlays/sheet/neo_bottom_sheet.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/time_picker/neo_time_picker_style.dart';

/// The texts of the time and duration pickers, English by default.
@immutable
class NeoTimePickerLabels {
  /// Creates the texts of a picker.
  const NeoTimePickerLabels({
    this.hours = 'Hours',
    this.minutes = 'Minutes',
    this.seconds = 'Seconds',
    this.hoursUnit = 'h',
    this.minutesUnit = 'min',
    this.secondsUnit = 's',
    this.done = 'Done',
    this.close = 'Close',
  });

  /// Caption of the hours wheel.
  final String hours;

  /// Caption of the minutes wheel.
  final String minutes;

  /// Caption of the seconds wheel.
  final String seconds;

  /// Unit after the hours of a duration, as in "1 h 30 min".
  final String hoursUnit;

  /// Unit after the minutes of a duration.
  final String minutesUnit;

  /// Unit after the seconds of a duration.
  final String secondsUnit;

  /// Label of the button that takes the picked value.
  final String done;

  /// Label, for screen readers, of the button that closes with nothing
  /// picked.
  final String close;

  /// The caption of [unit]'s wheel.
  String caption(NeoTimeUnit unit) => switch (unit) {
    NeoTimeUnit.hours => hours,
    NeoTimeUnit.minutes => minutes,
    NeoTimeUnit.seconds => seconds,
  };

  /// The short name of [unit] in a duration.
  String unit(NeoTimeUnit unit) => switch (unit) {
    NeoTimeUnit.hours => hoursUnit,
    NeoTimeUnit.minutes => minutesUnit,
    NeoTimeUnit.seconds => secondsUnit,
  };
}

/// The longest duration a duration picker offers by default.
const Duration neoDefaultMaxDuration = Duration(
  hours: 99,
  minutes: 59,
  seconds: 59,
);

/// Opens a bottom sheet with a wheel for each of [units] to pick a time of
/// day, starting at [initialTime], on the 24-hour clock.
///
/// [units] are the hours, with the minutes, and the seconds after them, if
/// wanted: the units it leaves out are zero in the result. The minutes
/// and seconds go by [minuteStep] and [secondStep], which must divide 60;
/// a starting value between steps is taken down to a step. Every wheel
/// goes round. [title] heads the sheet. The result is the time picked,
/// with the Done button, or null when the sheet is closed otherwise.
Future<NeoTimeOfDay?> showNeoTimePicker({
  required BuildContext context,
  required NeoTimeOfDay initialTime,
  Set<NeoTimeUnit> units = const {NeoTimeUnit.hours, NeoTimeUnit.minutes},
  int minuteStep = 1,
  int secondStep = 1,
  String? title,
  NeoTimePickerLabels labels = const NeoTimePickerLabels(),
  NeoTimePickerStyle? style,
}) {
  assert(
    units.contains(NeoTimeUnit.hours) && neoTimeUnitsInARow(units),
    'A time of day needs the hours, then the minutes, then the seconds.',
  );
  return _show(
    context: context,
    initial: initialTime.toDuration(),
    units: units,
    clock: true,
    max: const Duration(hours: 23, minutes: 59, seconds: 59),
    minuteStep: minuteStep,
    secondStep: secondStep,
    title: title,
    labels: labels,
    style: style,
  ).then((picked) => picked == null ? null : NeoTimeOfDay.fromDuration(picked));
}

/// Opens a bottom sheet with a wheel for each of [units] to pick a
/// duration, as for a timer, starting at [initialDuration].
///
/// [units] are any of the hours, minutes and seconds that follow one
/// another: the first one holds the whole of the duration in its unit
/// (from zero up to [max]), the others what is left, and the result is
/// their sum. The minutes and seconds go by [minuteStep] and [secondStep],
/// which must divide 60. The wheels after the first go round. A pick past
/// [max] is turned back to it. [title] heads the sheet. The result is the
/// duration picked, with the Done button, or null when the sheet is closed
/// otherwise.
Future<Duration?> showNeoDurationPicker({
  required BuildContext context,
  required Duration initialDuration,
  Set<NeoTimeUnit> units = const {
    NeoTimeUnit.hours,
    NeoTimeUnit.minutes,
    NeoTimeUnit.seconds,
  },
  Duration max = neoDefaultMaxDuration,
  int minuteStep = 1,
  int secondStep = 1,
  String? title,
  NeoTimePickerLabels labels = const NeoTimePickerLabels(),
  NeoTimePickerStyle? style,
}) {
  assert(
    neoTimeUnitsInARow(units),
    'The units must follow one another: hours, minutes, seconds.',
  );
  assert(!max.isNegative, 'max must not be negative.');
  return _show(
    context: context,
    initial: initialDuration,
    units: units,
    clock: false,
    max: max,
    minuteStep: minuteStep,
    secondStep: secondStep,
    title: title,
    labels: labels,
    style: style,
  );
}

/// Whether [units] are some and follow one another.
@visibleForTesting
bool neoTimeUnitsInARow(Set<NeoTimeUnit> units) {
  if (units.isEmpty) return false;
  final indexes = units.map((u) => u.index).toList()..sort();
  return indexes.last - indexes.first == indexes.length - 1;
}

/// [duration] in [units]: the first holds the whole of it in its unit,
/// the others what is left.
List<int> neoSplitDuration(Duration duration, Set<NeoTimeUnit> units) {
  final sorted = units.toList()..sort((a, b) => a.index - b.index);
  var left = duration.inSeconds;
  return [
    for (final unit in sorted)
      () {
        final size = _seconds(unit);
        final value = left ~/ size;
        left -= value * size;
        return value;
      }(),
  ];
}

/// The duration as text in [units], with [labels]' short names, leaving
/// out the units at zero: "1 h 30 min", "25 min", or "0 min" for none,
/// in the last unit.
String neoFormatDuration(
  Duration duration,
  Set<NeoTimeUnit> units, {
  NeoTimePickerLabels labels = const NeoTimePickerLabels(),
}) {
  final sorted = units.toList()..sort((a, b) => a.index - b.index);
  final values = neoSplitDuration(duration, units);
  final parts = [
    for (var i = 0; i < sorted.length; i++)
      if (values[i] != 0) '${values[i]} ${labels.unit(sorted[i])}',
  ];
  return parts.isEmpty ? '0 ${labels.unit(sorted.last)}' : parts.join(' ');
}

int _seconds(NeoTimeUnit unit) => switch (unit) {
  NeoTimeUnit.hours => Duration.secondsPerHour,
  NeoTimeUnit.minutes => Duration.secondsPerMinute,
  NeoTimeUnit.seconds => 1,
};

Future<Duration?> _show({
  required BuildContext context,
  required Duration initial,
  required Set<NeoTimeUnit> units,
  required bool clock,
  required Duration max,
  required int minuteStep,
  required int secondStep,
  required String? title,
  required NeoTimePickerLabels labels,
  required NeoTimePickerStyle? style,
}) {
  assert(minuteStep > 0 && 60 % minuteStep == 0, 'minuteStep must divide 60.');
  assert(secondStep > 0 && 60 % secondStep == 0, 'secondStep must divide 60.');
  final sorted = units.toList()..sort((a, b) => a.index - b.index);
  int step(NeoTimeUnit unit) => switch (unit) {
    NeoTimeUnit.hours => 1,
    NeoTimeUnit.minutes => minuteStep,
    NeoTimeUnit.seconds => secondStep,
  };
  final maxValues = neoSplitDuration(max, units);
  final wheels = [
    for (var i = 0; i < sorted.length; i++)
      if (clock || i > 0)
        _Wheel(
          unit: sorted[i],
          caption: labels.caption(sorted[i]),
          step: step(sorted[i]),
          count: (sorted[i] == NeoTimeUnit.hours ? 24 : 60) ~/ step(sorted[i]),
          loops: true,
        )
      else
        _Wheel(
          unit: sorted[i],
          caption: labels.caption(sorted[i]),
          step: step(sorted[i]),
          count: maxValues[0] ~/ step(sorted[i]) + 1,
          loops: false,
        ),
  ];
  final start = initial.isNegative
      ? Duration.zero
      : (initial > max ? max : initial);
  final values = neoSplitDuration(start, units);
  return showNeoBottomSheet<Duration>(
    context: context,
    builder: (context) => _PickerSheet(
      wheels: wheels,
      initial: [
        for (var i = 0; i < wheels.length; i++)
          values[i] ~/ wheels[i].step * wheels[i].step,
      ],
      max: clock ? null : max,
      title: title,
      labels: labels,
      style: style,
    ),
  );
}

/// One wheel: [count] values, [step] apart from zero.
@immutable
class _Wheel {
  const _Wheel({
    required this.unit,
    required this.caption,
    required this.step,
    required this.count,
    required this.loops,
  });

  final NeoTimeUnit unit;
  final String caption;
  final int step;
  final int count;
  final bool loops;
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({
    required this.wheels,
    required this.initial,
    required this.max,
    required this.title,
    required this.labels,
    required this.style,
  });

  final List<_Wheel> wheels;
  final List<int> initial;
  final Duration? max;
  final String? title;
  final NeoTimePickerLabels labels;
  final NeoTimePickerStyle? style;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  late final List<int> _values = [...widget.initial];
  late final List<FixedExtentScrollController> _controllers = [
    for (var i = 0; i < widget.wheels.length; i++)
      FixedExtentScrollController(
        initialItem: widget.initial[i] ~/ widget.wheels[i].step,
      ),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Duration get _total => Duration(
    seconds: [
      for (var i = 0; i < _values.length; i++)
        _values[i] * _seconds(widget.wheels[i].unit),
    ].fold(0, (a, b) => a + b),
  );

  void _changed(int wheel, int value) {
    setState(() => _values[wheel] = value);
    final max = widget.max;
    if (max == null || _total <= max) return;
    // Past the longest: turn the wheels back to it once this one stops.
    final units = {for (final w in widget.wheels) w.unit};
    final target = neoSplitDuration(max, units);
    for (var i = 0; i < widget.wheels.length; i++) {
      final w = widget.wheels[i];
      final value = target[i] ~/ w.step * w.step;
      if (value != _values[i]) _turn(i, value);
    }
  }

  void _turn(int wheel, int value) {
    final w = widget.wheels[wheel];
    final controller = _controllers[wheel];
    final current = controller.selectedItem;
    final index = value ~/ w.step;
    final item = w.loops ? current + index - current % w.count : index;
    _moveTo(controller, item);
  }

  void _moveTo(FixedExtentScrollController controller, int item) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      controller.jumpToItem(item);
    } else {
      controller.animateToItem(
        item,
        duration: context.neo.motion.standard,
        curve: context.neo.motion.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTimePickerStyle>([
      widget.style,
      neo.timePicker,
      neoTimePickerDefaults(neo),
    ]);
    final title = widget.title;
    final wheelGap = layers.value((s) => s.wheelGap);
    return NeoBottomSheet(
      semanticLabel: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                semanticLabel: widget.labels.close,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          SizedBox(height: neo.spacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < widget.wheels.length; i++) ...[
                if (i > 0) SizedBox(width: wheelGap),
                Expanded(
                  child: _WheelView(
                    wheel: widget.wheels[i],
                    controller: _controllers[i],
                    value: _values[i],
                    autofocus: i == 0,
                    style: layers,
                    onChanged: (value) => _changed(i, value),
                    onMove: (item) => _moveTo(_controllers[i], item),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: neo.spacing.lg),
          NeoButton(
            label: widget.labels.done,
            onPressed: () => Navigator.of(context).pop(_total),
          ),
        ],
      ),
    );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.delta);

  final int delta;
}

class _WheelView extends StatefulWidget {
  const _WheelView({
    required this.wheel,
    required this.controller,
    required this.value,
    required this.autofocus,
    required this.style,
    required this.onChanged,
    required this.onMove,
  });

  final _Wheel wheel;
  final FixedExtentScrollController controller;
  final int value;
  final bool autofocus;
  final NeoStyleLayers<NeoTimePickerStyle> style;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onMove;

  @override
  State<_WheelView> createState() => _WheelViewState();
}

class _WheelViewState extends State<_WheelView> {
  bool _focused = false;

  _Wheel get _wheel => widget.wheel;

  int get _index => widget.value ~/ _wheel.step;

  String _text(int index) => (index * _wheel.step).toString().padLeft(2, '0');

  // The index [delta] items away, or null past an end of a wheel that
  // does not go round.
  int? _indexAt(int delta) {
    final index = _index + delta;
    if (_wheel.loops) return index % _wheel.count;
    return index < 0 || index >= _wheel.count ? null : index;
  }

  void _step(int delta) {
    if (_indexAt(delta) == null) return;
    // Move from where the wheel is going, so quick steps add up.
    widget.onMove(widget.controller.selectedItem + delta);
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final style = widget.style;
    final extent = style.value((s) => s.itemExtent);
    final textStyle = style.value((s) => s.textStyle);
    final borderWidth = style.value((s) => s.selectionBorderWidth);
    final ring = neo.metrics.focusRingGap + neo.metrics.focusRingWidth;
    final up = _indexAt(1);
    final down = _indexAt(-1);

    Widget item(int index) => Center(
      child: Text(
        _text(index),
        maxLines: 1,
        style: textStyle.copyWith(
          color: index == _index
              ? style.value((s) => s.selectedTextColor)
              : style.value((s) => s.textColor),
        ),
      ),
    );

    final wheel = ListWheelScrollView.useDelegate(
      controller: widget.controller,
      itemExtent: extent,
      physics: const FixedExtentScrollPhysics(),
      perspective: 0.001,
      onSelectedItemChanged: (item) {
        unawaited(HapticFeedback.selectionClick());
        final index = _wheel.loops
            ? item % _wheel.count
            : item.clamp(0, _wheel.count - 1);
        widget.onChanged(index * _wheel.step);
      },
      childDelegate: _wheel.loops
          ? ListWheelChildLoopingListDelegate(
              children: [for (var i = 0; i < _wheel.count; i++) item(i)],
            )
          : ListWheelChildBuilderDelegate(
              childCount: _wheel.count,
              builder: (context, index) => item(index),
            ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            _wheel.caption.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style
                .value((s) => s.labelStyle)
                .copyWith(color: style.value((s) => s.labelColor)),
          ),
        ),
        SizedBox(height: style.value((s) => s.labelGap)),
        Semantics(
          label: _wheel.caption,
          value: _text(_index),
          increasedValue: up == null ? null : _text(up),
          decreasedValue: down == null ? null : _text(down),
          onIncrease: up == null ? null : () => _step(1),
          onDecrease: down == null ? null : () => _step(-1),
          child: FocusableActionDetector(
            autofocus: widget.autofocus,
            onShowFocusHighlight: (value) => setState(() => _focused = value),
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(-1),
              SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(1),
            },
            actions: {
              _StepIntent: CallbackAction<_StepIntent>(
                onInvoke: (intent) {
                  _step(intent.delta);
                  return null;
                },
              ),
            },
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // A tap on a number above or below turns the wheel to it.
                onTapUp: (details) {
                  final delta =
                      ((details.localPosition.dy - 1.5 * extent) / extent)
                          .round();
                  if (delta != 0) _step(delta);
                },
                child: SizedBox(
                  height: extent * 3,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: extent,
                        height: extent,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: style.value((s) => s.selectionColor),
                            border: borderWidth > 0
                                ? Border.all(
                                    color: style.value(
                                      (s) => s.selectionBorderColor,
                                    ),
                                    width: borderWidth,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      if (_focused)
                        Positioned(
                          left: -ring,
                          right: -ring,
                          top: extent - ring,
                          height: extent + 2 * ring,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: style.value((s) => s.focusColor),
                                width: neo.metrics.focusRingWidth,
                              ),
                            ),
                          ),
                        ),
                      // A mouse can drag the wheel too.
                      ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: PointerDeviceKind.values.toSet(),
                          scrollbars: false,
                        ),
                        child: wheel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The built-in time picker style for [neo]: neo_ui's wheels, the picked
/// number in an accent frame, the others muted.
@visibleForTesting
NeoTimePickerStyle neoTimePickerDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoTimePickerStyle(
    textColor: c.onSurfaceMuted,
    selectedTextColor: c.onAccent,
    textStyle: neo.typography.headline.copyWith(height: 1),
    selectionColor: c.accent,
    selectionBorderColor: c.border,
    selectionBorderWidth: m.borderWidth,
    focusColor: c.focus,
    labelColor: c.onBackground,
    labelStyle: neo.typography.label,
    itemExtent: 52,
    labelGap: s.xs,
    wheelGap: s.sm,
  );
}

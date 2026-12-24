import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/stepper/neo_stepper_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A number changed a step at a time with − and + buttons, as neo_ui's
/// stepper: a bordered box with [label] in capitals over the value, the
/// buttons at its end, + the primary one.
///
/// [NeoStepper.compact] is the small one, for a quantity in a row:
/// − value + in a box, with no label.
///
/// A press on a button moves [value] by [step], no further than [min] and
/// [max]; held, it goes on repeating. A button is disabled at its end, and
/// both are when [onChanged] is null. With a button focused, the up and
/// down arrow keys step it too. Screen readers read the value as an
/// adjustable named by [label] or [semanticLabel], and the buttons by
/// [decrementLabel] and [incrementLabel]. The value shows as [format]
/// makes it: by default, whole numbers without decimals.
class NeoStepper extends StatefulWidget {
  /// Creates a stepper.
  const NeoStepper({
    required this.value,
    required this.onChanged,
    super.key,
    this.label,
    this.min,
    this.max,
    this.step = 1,
    this.format,
    this.semanticLabel,
    this.decrementLabel = 'Decrease',
    this.incrementLabel = 'Increase',
    this.style,
  }) : _compact = false,
       assert(step > 0, 'step must be positive'),
       assert(
         min == null || max == null || min <= max,
         'min must not be greater than max',
       );

  /// Creates a compact stepper: − value + in a small box, with no label.
  const NeoStepper.compact({
    required this.value,
    required this.onChanged,
    super.key,
    this.min,
    this.max,
    this.step = 1,
    this.format,
    this.semanticLabel,
    this.decrementLabel = 'Decrease',
    this.incrementLabel = 'Increase',
    this.style,
  }) : _compact = true,
       label = null,
       assert(step > 0, 'step must be positive'),
       assert(
         min == null || max == null || min <= max,
         'min must not be greater than max',
       );

  /// The value shown.
  final double value;

  /// Called with the new value after a step; null disables the stepper.
  final ValueChanged<double>? onChanged;

  /// Text over the value, in capitals; also its name for screen readers.
  final String? label;

  /// The least value; none when null.
  final double? min;

  /// The greatest value; none when null.
  final double? max;

  /// How much a press changes the value.
  final double step;

  /// The text for a value, in place of the number.
  final String Function(double value)? format;

  /// Name of the value for screen readers when there is no [label].
  final String? semanticLabel;

  /// Label of the − button for screen readers.
  final String decrementLabel;

  /// Label of the + button for screen readers.
  final String incrementLabel;

  /// Overrides the theme's stepper style.
  final NeoStepperStyle? style;

  final bool _compact;

  @override
  State<NeoStepper> createState() => _NeoStepperState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('compact', value: _compact, ifTrue: 'compact'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.direction);

  final int direction;
}

class _NeoStepperState extends State<NeoStepper> {
  Timer? _repeat;
  // The value as far as the steps went: a held button steps on from it,
  // before the parent has rebuilt.
  double? _going;

  bool get _enabled => widget.onChanged != null;

  @override
  void didUpdateWidget(NeoStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _going = null;
    if (!_enabled) _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  // [value] moved by [direction] steps, within the limits, rid of the
  // binary fractions' dust (0.1 + 0.2).
  double? _stepped(double value, int direction) {
    var next = value + direction * widget.step;
    next = double.parse(next.toStringAsFixed(10));
    final min = widget.min;
    final max = widget.max;
    if (min != null) next = math.max(next, min);
    if (max != null) next = math.min(next, max);
    return next == value ? null : next;
  }

  bool _can(int direction) =>
      _enabled && _stepped(widget.value, direction) != null;

  bool _stepOnce(int direction, {bool held = false}) {
    final next = _stepped(
      held ? _going ?? widget.value : widget.value,
      direction,
    );
    if (!_enabled || next == null) return false;
    _going = next;
    widget.onChanged!(next);
    return true;
  }

  // Held: steps on, faster than a finger could press.
  void _startRepeat(int direction) {
    _stop();
    _going = null;
    if (!_stepOnce(direction, held: true)) return;
    _repeat = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || !_stepOnce(direction, held: true)) _stop();
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  String _text(double value) {
    final format = widget.format;
    if (format != null) return format(value);
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
  }

  Widget _button(int direction, NeoThemeData neo) {
    final can = _can(direction);
    final icon = Icon(direction < 0 ? NeoIcons.remove : NeoIcons.add);
    final label = direction < 0 ? widget.decrementLabel : widget.incrementLabel;
    void press() => _stepOnce(direction);
    void hold() => _startRepeat(direction);
    final button = direction < 0
        ? NeoIconButton(
            icon: icon,
            semanticLabel: label,
            onPressed: can ? press : null,
            onLongPress: can ? hold : null,
          )
        : NeoIconButton.primary(
            icon: icon,
            semanticLabel: label,
            onPressed: can ? press : null,
            onLongPress: can ? hold : null,
          );
    return Listener(
      onPointerUp: (_) => _stop(),
      onPointerCancel: (_) => _stop(),
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoStepperStyle>([
      widget.style,
      neo.stepper,
      neoStepperDefaults(neo),
    ]);
    final states = {if (!_enabled) WidgetState.disabled};
    Color color(WidgetStateProperty<Color?>? Function(NeoStepperStyle) get) =>
        layers.resolve(get, states);
    final compact = widget._compact;
    final gap = layers.value((s) => s.gap);
    final label = widget.label;
    final text = _text(widget.value);
    final up = _stepped(widget.value, 1);
    final down = _stepped(widget.value, -1);

    final valueText = Text(
      text,
      maxLines: 1,
      textAlign: compact ? TextAlign.center : null,
      style: layers
          .value((s) => compact ? s.compactValueStyle : s.valueStyle)
          .copyWith(color: color((s) => s.valueColor)),
    );
    final value = Semantics(
      label: label ?? widget.semanticLabel,
      value: text,
      increasedValue: _enabled && up != null ? _text(up) : null,
      decreasedValue: _enabled && down != null ? _text(down) : null,
      onIncrease: _enabled && up != null ? () => _stepOnce(1) : null,
      onDecrease: _enabled && down != null ? () => _stepOnce(-1) : null,
      child: ExcludeSemantics(
        child: compact
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: layers.value((s) => s.compactValueWidth),
                ),
                child: valueText,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (label != null)
                    Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: layers
                          .value((s) => s.labelStyle)
                          .copyWith(color: color((s) => s.labelColor)),
                    ),
                  valueText,
                ],
              ),
      ),
    );

    final row = Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: compact
          ? [
              _button(-1, neo),
              SizedBox(width: gap),
              value,
              SizedBox(width: gap),
              _button(1, neo),
            ]
          : [
              Expanded(child: value),
              SizedBox(width: gap),
              _button(-1, neo),
              SizedBox(width: gap),
              _button(1, neo),
            ],
    );

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
      },
      child: Actions(
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) {
              _stepOnce(intent.direction);
              return null;
            },
          ),
        },
        child: NeoSurface(
          color: color((s) => s.backgroundColor),
          borderColor: color((s) => s.borderColor),
          borderWidth: layers.value((s) => s.borderWidth),
          radius: layers.value((s) => s.radius),
          shadowOffset: Offset.zero,
          padding: layers.value((s) => compact ? s.compactPadding : s.padding),
          child: row,
        ),
      ),
    );
  }
}

/// The built-in stepper style for [neo]: neo_ui's, a box with a border
/// and no shadow, the value in the headline style.
@visibleForTesting
NeoStepperStyle neoStepperDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  return NeoStepperStyle(
    backgroundColor: EnabledOr(c.surface, c.disabled),
    borderColor: EnabledOr(c.border, c.onDisabled),
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsetsDirectional.fromSTEB(s.sm, s.xs, s.xs, s.xs),
    compactPadding: EdgeInsets.all(s.xxs),
    labelColor: EnabledOr(c.onSurface, c.onDisabled),
    labelStyle: t.label,
    valueColor: EnabledOr(c.onSurface, c.onDisabled),
    valueStyle: t.headline,
    compactValueStyle: t.title,
    compactValueWidth: 40,
    gap: s.xxs,
  );
}

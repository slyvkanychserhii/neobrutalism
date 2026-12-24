import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/slider/slider_core.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/slider/neo_slider_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// The two values of a [NeoRangeSlider]: [start] no greater than [end].
@immutable
class NeoRangeValues {
  /// Creates a range.
  const NeoRangeValues(this.start, this.end)
    : assert(start <= end, 'start must not be greater than end');

  /// The lower value.
  final double start;

  /// The higher value.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is NeoRangeValues && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'NeoRangeValues($start, $end)';
}

enum _Thumb { start, end }

/// A slider with two thumbs, to pick a range between [min] and [max]: the
/// track is filled between them. It looks like a `NeoSlider`, from
/// [style], then `NeoThemeData.slider`.
///
/// A tap on the track moves the nearer thumb there; a drag moves it
/// along. The thumbs do not pass each other, and may meet. A held thumb
/// presses into its shadow and shows its label above it: [startLabel] or
/// [endLabel], such as its value. [minLabel] and [maxLabel] name the ends
/// under the track. With [divisions] the values snap to that many equal
/// steps, marked on the track.
///
/// Each thumb takes the focus on its own, the start one first: the arrow
/// keys move it by a step (a twentieth of the range without
/// [divisions]), Page Up and Page Down by a tenth, Home and End as far
/// as they go. Screen readers read each as a slider, named by
/// [startSemanticLabel] and [endSemanticLabel], with its value from
/// [semanticFormatterCallback] (the share of the range in percent by
/// default).
///
/// The slider does not change [values] itself: [onChanged] gets each new
/// range, [onChangeStart] and [onChangeEnd] the ranges when a change
/// begins and ends. It is disabled when [onChanged] is null.
class NeoRangeSlider extends StatefulWidget {
  /// Creates a range slider.
  const NeoRangeSlider({
    required this.values,
    required this.onChanged,
    super.key,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.startLabel,
    this.endLabel,
    this.minLabel,
    this.maxLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.startSemanticLabel = 'Start',
    this.endSemanticLabel = 'End',
    this.semanticFormatterCallback,
    this.style,
    this.mouseCursor,
    this.enableFeedback = true,
  }) : assert(min <= max, 'min must not be greater than max'),
       assert(divisions == null || divisions > 0, 'divisions must be > 0');

  /// The range, both values between [min] and [max].
  final NeoRangeValues values;

  /// Called with each new range while it changes; disabled when null.
  final ValueChanged<NeoRangeValues>? onChanged;

  /// The value at the start of the track.
  final double min;

  /// The value at the end of the track.
  final double max;

  /// The number of equal steps the values snap to, marked on the track;
  /// continuous when null.
  final int? divisions;

  /// Text shown above the start thumb while it is held. None when null.
  final String? startLabel;

  /// Text shown above the end thumb while it is held. None when null.
  final String? endLabel;

  /// Text under the start of the track, such as [min]. None when null.
  final String? minLabel;

  /// Text under the end of the track, such as [max]. None when null.
  final String? maxLabel;

  /// Called with the range when a change begins.
  final ValueChanged<NeoRangeValues>? onChangeStart;

  /// Called with the range when a change ends.
  final ValueChanged<NeoRangeValues>? onChangeEnd;

  /// Label of the start thumb for screen readers.
  final String startSemanticLabel;

  /// Label of the end thumb for screen readers.
  final String endSemanticLabel;

  /// Turns a value into text for screen readers. Defaults to the share of
  /// the range in percent.
  final String Function(double value)? semanticFormatterCallback;

  /// Overrides the theme's slider style.
  final NeoSliderStyle? style;

  /// Cursor over the slider. Defaults to a click cursor when enabled.
  final MouseCursor? mouseCursor;

  /// Whether each step of a slider with [divisions] plays a selection
  /// click haptic while dragged.
  final bool enableFeedback;

  @override
  State<NeoRangeSlider> createState() => _NeoRangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NeoRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoRangeSliderState extends State<NeoRangeSlider> {
  bool _hovered = false;
  final Set<_Thumb> _focused = {};

  // The thumb a pointer moves, while it does.
  _Thumb? _active;
  bool _dragging = false;
  // The thumb that shows pressed: while active, and a moment after a
  // press no frame has shown yet.
  _Thumb? _pressed;
  final Stopwatch _pressedFor = Stopwatch();
  Timer? _release;
  // The thumb drawn over the other, where they meet: the last one moved.
  _Thumb _top = _Thumb.end;

  // The last range given to onChanged during a change, for onChangeEnd.
  NeoRangeValues _current = const NeoRangeValues(0, 0);

  // The geometry of the last layout, to turn a position into a value.
  double _travel = 0;
  double _thumbHalf = 0;

  bool get _enabled => widget.onChanged != null;

  double get _range => widget.max - widget.min;

  double _tOf(double value) =>
      _range == 0 ? 0 : ((value - widget.min) / _range).clamp(0.0, 1.0);

  double _value(_Thumb thumb, [NeoRangeValues? values]) {
    final v = values ?? widget.values;
    return thumb == _Thumb.start ? v.start : v.end;
  }

  double get _step {
    final divisions = widget.divisions;
    return divisions == null ? 0.05 : 1 / divisions;
  }

  @override
  void didUpdateWidget(NeoRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _active != null) _end();
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }

  double _snap(double t) {
    final divisions = widget.divisions;
    final clamped = t.clamp(0.0, 1.0);
    if (divisions == null) return clamped;
    return (clamped * divisions).round() / divisions;
  }

  double _valueAt(double t) => widget.min + _snap(t) * _range;

  // [values] with [thumb] at [value], held back by the other thumb.
  NeoRangeValues _with(NeoRangeValues values, _Thumb thumb, double value) =>
      thumb == _Thumb.start
      ? NeoRangeValues(math.min(value, values.end), values.end)
      : NeoRangeValues(values.start, math.max(value, values.start));

  void _change(NeoRangeValues values) {
    if (values == _current) return;
    if (widget.divisions != null && widget.enableFeedback && _active != null) {
      unawaited(HapticFeedback.selectionClick());
    }
    _current = values;
    widget.onChanged?.call(values);
  }

  double _tAt(Offset globalPosition) {
    final box = context.findRenderObject()! as RenderBox;
    final dx = box.globalToLocal(globalPosition).dx;
    if (_travel <= 0) return 0;
    final t = (dx - _thumbHalf) / _travel;
    return Directionality.of(context) == TextDirection.rtl ? 1 - t : t;
  }

  // The thumb nearer to [t]; where they meet, the one that can move that
  // way.
  _Thumb _nearer(double t) {
    final start = _tOf(widget.values.start);
    final end = _tOf(widget.values.end);
    if (start == end) return t > end ? _Thumb.end : _Thumb.start;
    return (t - start).abs() <= (t - end).abs() ? _Thumb.start : _Thumb.end;
  }

  void _start(Offset globalPosition) {
    if (!_enabled) return;
    final t = _tAt(globalPosition);
    if (_active == null) {
      final thumb = _nearer(t);
      _active = thumb;
      _current = widget.values;
      _release?.cancel();
      _pressedFor
        ..reset()
        ..start();
      setState(() {
        _pressed = thumb;
        _top = thumb;
      });
      widget.onChangeStart?.call(widget.values);
    }
    _change(_with(_current, _active!, _valueAt(t)));
  }

  void _move(Offset globalPosition) {
    final thumb = _active;
    if (thumb != null) {
      _change(_with(_current, thumb, _valueAt(_tAt(globalPosition))));
    }
  }

  void _end() {
    if (_active == null) return;
    _active = null;
    _dragging = false;
    widget.onChangeEnd?.call(_current);
    final hold = context.neo.motion.pressHold - _pressedFor.elapsed;
    if (hold > Duration.zero) {
      _release = Timer(hold, () {
        if (mounted) setState(() => _pressed = null);
      });
    } else {
      setState(() => _pressed = null);
    }
  }

  void _tapCancelled() => scheduleMicrotask(() {
    if (mounted && !_dragging) _end();
  });

  // Moves [thumb] to the share [t] of the range, by the keyboard or a
  // screen reader.
  void _set(_Thumb thumb, double t) {
    if (!_enabled) return;
    final values = _with(widget.values, thumb, _valueAt(t));
    if (values == widget.values) return;
    setState(() => _top = thumb);
    widget.onChangeStart?.call(widget.values);
    _current = values;
    widget.onChanged?.call(values);
    widget.onChangeEnd?.call(values);
  }

  void _adjust(_Thumb thumb, double delta) =>
      _set(thumb, _tOf(_value(thumb)) + delta);

  String _format(double value) {
    final format = widget.semanticFormatterCallback;
    if (format != null) return format(value);
    return '${(_tOf(value) * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoSliderStyle>([
      widget.style,
      neo.slider,
      neoSliderDefaults(neo),
    ]);
    Set<WidgetState> statesOf(_Thumb? thumb) => {
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _hovered) WidgetState.hovered,
      if (_enabled && thumb != null && _focused.contains(thumb))
        WidgetState.focused,
      if (_enabled && thumb != null && _pressed == thumb) WidgetState.pressed,
    };
    final states = statesOf(null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final thumbSize = layers.value((s) => s.thumbSize);
    final trackHeight = layers.value((s) => s.trackHeight);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final shadowX = restingShadow.dx.abs();
    final shadowY = restingShadow.dy.abs();
    final border = layers.resolve((s) => s.borderColor, states);
    final height = math.max(neo.metrics.minTapTarget, thumbSize + shadowY);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth ? constraints.maxWidth : 200;
        _travel = math.max(0, width - thumbSize - shadowX).toDouble();
        _thumbHalf = thumbSize / 2;
        double visual(double t) => rtl ? 1 - t : t;
        final start = visual(_tOf(widget.values.start));
        final end = visual(_tOf(widget.values.end));
        final boxLeft = restingShadow.dx < 0 ? shadowX : 0;
        final thumbTop = (height - thumbSize - shadowY) / 2;
        final boxTop = thumbTop + (restingShadow.dy < 0 ? shadowY : 0);
        final trackTop = boxTop + (thumbSize - trackHeight) / 2;
        final trackLeft = boxLeft + _thumbHalf;

        Widget thumb(_Thumb which) {
          final states = statesOf(which);
          final t = which == _Thumb.start ? start : end;
          final value = _value(which);
          final at = _tOf(value);
          final other = _tOf(_value(_Thumb.values[1 - which.index]));
          // Up to the other thumb, as far as a step goes.
          final up = which == _Thumb.start
              ? math.min(at + _step, other)
              : math.min(at + _step, 1).toDouble();
          final down = which == _Thumb.start
              ? math.max(at - _step, 0).toDouble()
              : math.max(at - _step, other);
          final canUp = _enabled && _valueAt(up) != value;
          final canDown = _enabled && _valueAt(down) != value;
          void forward() => _adjust(which, rtl ? -_step : _step);
          void back() => _adjust(which, rtl ? _step : -_step);
          final page = math.max(_step, 0.1);
          return Positioned(
            // Keyed: the thumbs keep their focus when their order changes.
            key: ValueKey(which),
            left: t * _travel,
            top: thumbTop,
            child: Semantics(
              container: true,
              slider: true,
              enabled: _enabled,
              label: which == _Thumb.start
                  ? widget.startSemanticLabel
                  : widget.endSemanticLabel,
              value: _format(value),
              increasedValue: canUp ? _format(_valueAt(up)) : null,
              decreasedValue: canDown ? _format(_valueAt(down)) : null,
              onIncrease: canUp ? () => _adjust(which, _step) : null,
              onDecrease: canDown ? () => _adjust(which, -_step) : null,
              child: FocusableActionDetector(
                enabled: _enabled,
                onShowFocusHighlight: (value) => setState(() {
                  if (value) {
                    _focused.add(which);
                    _top = which;
                  } else {
                    _focused.remove(which);
                  }
                }),
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowRight): _Forward(),
                  SingleActivator(LogicalKeyboardKey.arrowLeft): _Back(),
                  SingleActivator(LogicalKeyboardKey.arrowUp): _Up(),
                  SingleActivator(LogicalKeyboardKey.arrowDown): _Down(),
                  SingleActivator(LogicalKeyboardKey.pageUp): _PageUp(),
                  SingleActivator(LogicalKeyboardKey.pageDown): _PageDown(),
                  SingleActivator(LogicalKeyboardKey.home): _Home(),
                  SingleActivator(LogicalKeyboardKey.end): _End(),
                },
                actions: {
                  _Forward: CallbackAction<_Forward>(
                    onInvoke: (_) => forward(),
                  ),
                  _Back: CallbackAction<_Back>(onInvoke: (_) => back()),
                  _Up: CallbackAction<_Up>(
                    onInvoke: (_) => _adjust(which, _step),
                  ),
                  _Down: CallbackAction<_Down>(
                    onInvoke: (_) => _adjust(which, -_step),
                  ),
                  _PageUp: CallbackAction<_PageUp>(
                    onInvoke: (_) => _adjust(which, page),
                  ),
                  _PageDown: CallbackAction<_PageDown>(
                    onInvoke: (_) => _adjust(which, -page),
                  ),
                  _Home: CallbackAction<_Home>(onInvoke: (_) => _set(which, 0)),
                  _End: CallbackAction<_End>(onInvoke: (_) => _set(which, 1)),
                },
                child: NeoSurface(
                  pressed: states.contains(WidgetState.pressed),
                  focused: states.contains(WidgetState.focused),
                  color: layers.resolve((s) => s.thumbColor, states),
                  borderColor: border,
                  shadowColor: layers.resolve((s) => s.shadowColor, states),
                  shadowOffset: layers.resolve((s) => s.shadowOffset, states),
                  shadowSpace: restingShadow,
                  borderWidth: borderWidth,
                  radius: radius,
                  child: SizedBox.square(
                    dimension: math
                        .max(0, thumbSize - 2 * borderWidth)
                        .toDouble(),
                  ),
                ),
              ),
            ),
          );
        }

        Widget? label(_Thumb which) {
          final text = which == _Thumb.start
              ? widget.startLabel
              : widget.endLabel;
          if (text == null || _pressed != which || !_enabled) return null;
          final t = which == _Thumb.start ? start : end;
          return Positioned(
            left: t * _travel + boxLeft + _thumbHalf,
            top: boxTop - neoSliderLabelGap,
            child: NeoSliderValueLabel(
              text: text,
              style: layers,
              borderColor: border,
            ),
          );
        }

        final under = _top == _Thumb.end ? _Thumb.start : _Thumb.end;
        Widget track = SizedBox(
          width: width.toDouble(),
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: trackLeft,
                top: trackTop,
                width: _travel,
                height: trackHeight,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: NeoSliderTrackPainter(
                      from: math.min(start, end),
                      to: math.max(start, end),
                      divisions: widget.divisions,
                      tickColor: layers.resolve((s) => s.tickColor, states),
                      activeTickColor: layers.resolve(
                        (s) => s.activeTickColor,
                        states,
                      ),
                      tickWidth: neo.metrics.borderWidthThin,
                      color: layers.resolve((s) => s.trackColor, states),
                      activeColor: layers.resolve(
                        (s) => s.activeTrackColor,
                        states,
                      ),
                      borderColor: border,
                      borderWidth: borderWidth,
                      radius: radius,
                    ),
                  ),
                ),
              ),
              // The start one first in the focus order, the last moved
              // one drawn on top.
              for (final which in _Thumb.values)
                if (which == under) thumb(which),
              for (final which in _Thumb.values)
                if (which != under) thumb(which),
              ?label(_Thumb.start),
              ?label(_Thumb.end),
            ],
          ),
        );
        track = MouseRegion(
          cursor:
              widget.mouseCursor ??
              (_enabled ? SystemMouseCursors.click : MouseCursor.defer),
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: _enabled ? (d) => _start(d.globalPosition) : null,
            onTapUp: _enabled ? (_) => _end() : null,
            onTapCancel: _enabled ? _tapCancelled : null,
            onHorizontalDragStart: _enabled
                ? (d) {
                    _dragging = true;
                    _start(d.globalPosition);
                  }
                : null,
            onHorizontalDragUpdate: _enabled
                ? (d) => _move(d.globalPosition)
                : null,
            onHorizontalDragEnd: _enabled ? (_) => _end() : null,
            onHorizontalDragCancel: _enabled ? _end : null,
            dragStartBehavior: DragStartBehavior.down,
            child: track,
          ),
        );
        final minLabel = widget.minLabel;
        final maxLabel = widget.maxLabel;
        if (minLabel == null && maxLabel == null) return track;
        return neoSliderWithEndLabels(
          context: context,
          track: track,
          width: width.toDouble(),
          trackLeft: trackLeft,
          travel: _travel,
          minLabel: minLabel,
          maxLabel: maxLabel,
          style: layers
              .value((s) => s.rangeLabelTextStyle)
              .copyWith(
                color: layers.resolve((s) => s.rangeLabelColor, states),
              ),
        );
      },
    );
  }
}

class _Forward extends Intent {
  const _Forward();
}

class _Back extends Intent {
  const _Back();
}

class _Up extends Intent {
  const _Up();
}

class _Down extends Intent {
  const _Down();
}

class _PageUp extends Intent {
  const _PageUp();
}

class _PageDown extends Intent {
  const _PageDown();
}

class _Home extends Intent {
  const _Home();
}

class _End extends Intent {
  const _End();
}

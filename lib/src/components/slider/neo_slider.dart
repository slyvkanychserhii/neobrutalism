import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/toggle/toggle_core.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/slider/neo_slider_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A slider: a bordered track, filled from its start to a square thumb
/// with a hard shadow, to pick a value between [min] and [max].
///
/// A tap on the track moves the thumb there; a drag moves it along. The
/// thumb presses into its shadow while held, as a button does, and shows
/// [label] above it, such as the value. [minLabel] and [maxLabel] name
/// the ends under the track. With [divisions] the value snaps
/// to that many equal steps, marked on the track. The arrow keys
/// move it by a step (a twentieth of the range without [divisions]),
/// Page Up and Page Down by a tenth, Home and End to the ends.
///
/// The slider does not change [value] itself: [onChanged] gets each new
/// value, [onChangeStart] and [onChangeEnd] the values when a change
/// begins and ends. It is disabled when [onChanged] is null.
///
/// It takes the width it is given (200 when that is unbounded) and is at
/// least `NeoMetrics.minTapTarget` high. Its look comes from [style], then
/// `NeoThemeData.slider`, then defaults derived from the theme.
class NeoSlider extends StatefulWidget {
  /// Creates a slider.
  const NeoSlider({
    required this.value,
    required this.onChanged,
    super.key,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.minLabel,
    this.maxLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.enableFeedback = true,
  }) : assert(min <= max, 'min must not be greater than max'),
       assert(
         value >= min && value <= max,
         'value must be between min and max',
       ),
       assert(divisions == null || divisions > 0, 'divisions must be > 0');

  /// The current value, between [min] and [max].
  final double value;

  /// Called with each new value while it changes; disabled when null.
  final ValueChanged<double>? onChanged;

  /// The value at the start of the track.
  final double min;

  /// The value at the end of the track.
  final double max;

  /// The number of equal steps the value snaps to, marked on the track;
  /// continuous when null.
  final int? divisions;

  /// Text shown above the thumb while it is held, such as the value. None
  /// when null. Screen readers read the value instead.
  final String? label;

  /// Text under the start of the track, such as [min]. None when null.
  final String? minLabel;

  /// Text under the end of the track, such as [max]. None when null.
  final String? maxLabel;

  /// Called with the value when a change begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a change ends.
  final ValueChanged<double>? onChangeEnd;

  /// Label for screen readers.
  final String? semanticLabel;

  /// Turns the value into text for screen readers. Defaults to the share of
  /// the range in percent.
  final String Function(double value)? semanticFormatterCallback;

  /// Overrides the theme's slider style.
  final NeoSliderStyle? style;

  /// Focus node; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Cursor over the slider. Defaults to a click cursor when enabled.
  final MouseCursor? mouseCursor;

  /// Whether each step of a slider with [divisions] plays a selection
  /// click haptic while dragged.
  final bool enableFeedback;

  @override
  State<NeoSlider> createState() => _NeoSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('minLabel', minLabel, defaultValue: null))
      ..add(StringProperty('maxLabel', maxLabel, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _NeoSliderState extends State<NeoSlider> {
  bool _hovered = false;
  bool _focused = false;

  // A change by pointer is going on.
  bool _active = false;
  bool _dragging = false;
  // The thumb shows pressed: while active, and a moment after a press no
  // frame has shown yet.
  bool _pressed = false;
  final Stopwatch _pressedFor = Stopwatch();
  Timer? _release;

  // The last value given to onChanged during a change, for onChangeEnd.
  double _current = 0;

  // The geometry of the last layout, to turn a position into a value.
  double _travel = 0;
  double _thumbHalf = 0;

  bool get _enabled => widget.onChanged != null;

  double get _range => widget.max - widget.min;

  double get _t => _range == 0 ? 0 : (widget.value - widget.min) / _range;

  // A keyboard or screen reader step, as a share of the range.
  double get _step {
    final divisions = widget.divisions;
    return divisions == null ? 0.05 : 1 / divisions;
  }

  @override
  void didUpdateWidget(NeoSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _active) _end();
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

  void _change(double value) {
    if (value == _current) return;
    final divisions = widget.divisions;
    if (divisions != null && widget.enableFeedback && _active) {
      unawaited(HapticFeedback.selectionClick());
    }
    _current = value;
    widget.onChanged?.call(value);
  }

  double _tAt(Offset globalPosition) {
    final box = context.findRenderObject()! as RenderBox;
    final dx = box.globalToLocal(globalPosition).dx;
    if (_travel <= 0) return 0;
    final t = (dx - _thumbHalf) / _travel;
    return Directionality.of(context) == TextDirection.rtl ? 1 - t : t;
  }

  void _start(Offset globalPosition) {
    if (!_enabled) return;
    if (!_active) {
      _active = true;
      _current = widget.value;
      _release?.cancel();
      _pressedFor
        ..reset()
        ..start();
      setState(() => _pressed = true);
      widget.onChangeStart?.call(widget.value);
    }
    _change(_valueAt(_tAt(globalPosition)));
  }

  void _move(Offset globalPosition) {
    if (_active) _change(_valueAt(_tAt(globalPosition)));
  }

  void _end() {
    if (!_active) return;
    _active = false;
    _dragging = false;
    widget.onChangeEnd?.call(_current);
    // A press that ends before it was seen stays a moment, as a button's.
    final hold = context.neo.motion.pressHold - _pressedFor.elapsed;
    if (hold > Duration.zero) {
      _release = Timer(hold, () {
        if (mounted) setState(() => _pressed = false);
      });
    } else {
      setState(() => _pressed = false);
    }
  }

  // A tap that loses to a drag is cancelled just before the drag starts:
  // the change goes on with the drag.
  void _tapCancelled() => scheduleMicrotask(() {
    if (mounted && !_dragging) _end();
  });

  void _adjust(double delta) {
    if (!_enabled) return;
    final value = _valueAt(_t + delta);
    if (value == widget.value) return;
    widget.onChangeStart?.call(widget.value);
    _current = value;
    widget.onChanged?.call(value);
    widget.onChangeEnd?.call(value);
  }

  void _to(double t) {
    if (!_enabled) return;
    final value = _valueAt(t);
    if (value == widget.value) return;
    widget.onChangeStart?.call(widget.value);
    _current = value;
    widget.onChanged?.call(value);
    widget.onChangeEnd?.call(value);
  }

  String _format(double value) {
    final format = widget.semanticFormatterCallback;
    if (format != null) return format(value);
    final t = _range == 0 ? 0 : (value - widget.min) / _range;
    return '${(t * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoSliderStyle>([
      widget.style,
      neo.slider,
      _defaults(neo),
    ]);
    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _hovered) WidgetState.hovered,
      if (_enabled && _focused) WidgetState.focused,
      if (_enabled && _pressed) WidgetState.pressed,
    };
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final label = widget.label;
    final minLabel = widget.minLabel;
    final maxLabel = widget.maxLabel;
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final thumbSize = layers.value((s) => s.thumbSize);
    final trackHeight = layers.value((s) => s.trackHeight);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final shadowX = restingShadow.dx.abs();
    final shadowY = restingShadow.dy.abs();
    final border = layers.resolve((s) => s.borderColor, states);
    final height = math.max(neo.metrics.minTapTarget, thumbSize + shadowY);

    final up = math.min(_t + _step, 1).toDouble();
    final down = math.max(_t - _step, 0).toDouble();
    final increase = _enabled && _t < 1 ? () => _adjust(_step) : null;
    final decrease = _enabled && _t > 0 ? () => _adjust(-_step) : null;
    void forward() => _adjust(rtl ? -_step : _step);
    void back() => _adjust(rtl ? _step : -_step);

    final slider = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth ? constraints.maxWidth : 200;
        _travel = math.max(0, width - thumbSize - shadowX).toDouble();
        _thumbHalf = thumbSize / 2;
        final t = rtl ? 1 - _t : _t;
        // The surface of the thumb, its shadow's room included, sits in
        // the middle; the track lines up with the middle of its box.
        // A shadow up or to the left puts the box at the far side of the
        // thumb's surface.
        final boxLeft = restingShadow.dx < 0 ? shadowX : 0;
        final thumbTop = (height - thumbSize - shadowY) / 2;
        final boxTop = thumbTop + (restingShadow.dy < 0 ? shadowY : 0);
        final trackTop = boxTop + (thumbSize - trackHeight) / 2;
        final trackLeft = boxLeft + _thumbHalf;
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
                child: CustomPaint(
                  painter: _TrackPainter(
                    fill: t,
                    fromEnd: rtl,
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
              Positioned(
                left: t * _travel,
                top: thumbTop,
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
              if (label != null && states.contains(WidgetState.pressed))
                Positioned(
                  left: t * _travel + boxLeft + _thumbHalf,
                  top: boxTop - _labelGap,
                  child: IgnorePointer(
                    // Its middle over the thumb's, its bottom above it.
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -1),
                      child: NeoSurface(
                        color: layers.value((s) => s.valueIndicatorColor),
                        borderColor: border,
                        borderWidth: borderWidth,
                        radius: radius,
                        shadowOffset: Offset.zero,
                        padding: EdgeInsets.symmetric(
                          horizontal: neo.spacing.xs,
                          vertical: neo.spacing.xxs,
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          style: layers
                              .value((s) => s.valueIndicatorTextStyle)
                              .copyWith(
                                color: layers.value(
                                  (s) => s.valueIndicatorTextColor,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        track = GestureDetector(
          behavior: HitTestBehavior.opaque,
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
        );
        if (minLabel == null && maxLabel == null) return track;
        // The labels of the ends, under the ends of the track: the start
        // one from its start, the end one to its end. A tap on them does
        // not move the thumb.
        final rangeStyle = layers
            .value((s) => s.rangeLabelTextStyle)
            .copyWith(color: layers.resolve((s) => s.rangeLabelColor, states));
        return SizedBox(
          width: width.toDouble(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              track,
              Padding(
                padding: EdgeInsets.only(
                  left: trackLeft,
                  right: math.max(0, width - trackLeft - _travel).toDouble(),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(minLabel ?? '', style: rangeStyle)),
                    SizedBox(width: neo.spacing.xs),
                    Expanded(
                      child: Text(
                        maxLabel ?? '',
                        style: rangeStyle,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      value: _format(widget.value),
      increasedValue: _format(_valueAt(up)),
      decreasedValue: _format(_valueAt(down)),
      onIncrease: increase,
      onDecrease: decrease,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor:
            widget.mouseCursor ??
            (_enabled ? SystemMouseCursors.click : MouseCursor.defer),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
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
          _Forward: CallbackAction<_Forward>(onInvoke: (_) => forward()),
          _Back: CallbackAction<_Back>(onInvoke: (_) => back()),
          _Up: CallbackAction<_Up>(onInvoke: (_) => _adjust(_step)),
          _Down: CallbackAction<_Down>(onInvoke: (_) => _adjust(-_step)),
          _PageUp: CallbackAction<_PageUp>(
            onInvoke: (_) => _adjust(math.max(_step, 0.1)),
          ),
          _PageDown: CallbackAction<_PageDown>(
            onInvoke: (_) => _adjust(-math.max(_step, 0.1)),
          ),
          _Home: CallbackAction<_Home>(onInvoke: (_) => _to(0)),
          _End: CallbackAction<_End>(onInvoke: (_) => _to(1)),
        },
        child: ExcludeSemantics(child: slider),
      ),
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

/// The track: a bordered bar filled up to [fill] of its length, from its
/// start (or its end, with [fromEnd]).
class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.fill,
    required this.fromEnd,
    required this.divisions,
    required this.tickColor,
    required this.activeTickColor,
    required this.tickWidth,
    required this.color,
    required this.activeColor,
    required this.borderColor,
    required this.borderWidth,
    required this.radius,
  });

  final double fill;
  final bool fromEnd;
  final int? divisions;
  final Color tickColor;
  final Color activeTickColor;
  final double tickWidth;
  final Color color;
  final Color activeColor;
  final Color borderColor;
  final double borderWidth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final inner = outer.deflate(borderWidth);
    canvas
      ..drawRRect(outer, Paint()..color = borderColor)
      ..drawRRect(inner, Paint()..color = color)
      ..save()
      ..clipRRect(inner);
    final filled = size.width * fill;
    final rect = fromEnd
        ? Rect.fromLTRB(size.width - filled, 0, size.width, size.height)
        : Rect.fromLTRB(0, 0, filled, size.height);
    canvas.drawRect(rect, Paint()..color = activeColor);
    // A mark at each step between the ends, unless they would crowd.
    final divisions = this.divisions;
    if (divisions != null && size.width / divisions >= _minTickSpacing) {
      for (var i = 1; i < divisions; i++) {
        final x = size.width * i / divisions;
        final active = fromEnd ? x >= size.width - filled : x <= filled;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, size.height / 2),
            width: tickWidth,
            height: inner.height,
          ),
          Paint()..color = active ? activeTickColor : tickColor,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.fill != fill ||
      old.fromEnd != fromEnd ||
      old.divisions != divisions ||
      old.tickColor != tickColor ||
      old.activeTickColor != activeTickColor ||
      old.tickWidth != tickWidth ||
      old.color != color ||
      old.activeColor != activeColor ||
      old.borderColor != borderColor ||
      old.borderWidth != borderWidth ||
      old.radius != radius;
}

/// The least space between two step marks; closer, they are left out.
const double _minTickSpacing = 8;

/// The gap between the thumb and the label above it.
const double _labelGap = 8;

NeoSliderStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoSliderStyle(
    trackColor: EnabledOr(c.surface, c.disabled),
    activeTrackColor: EnabledOr(c.primary, c.onDisabled),
    tickColor: EnabledOr(c.border, c.onDisabled),
    activeTickColor: EnabledOr(c.onPrimary, c.disabled),
    thumbColor: EnabledOr(c.accent, c.disabled),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: neoToggleShadow(neo),
    // The label is the dark (light, in the dark theme) inverse of the page.
    valueIndicatorColor: c.inverse,
    valueIndicatorTextColor: c.onInverse,
    valueIndicatorTextStyle: neo.typography.button,
    rangeLabelColor: EnabledOr(c.onSurfaceMuted, c.onDisabled),
    rangeLabelTextStyle: neo.typography.caption,
    borderWidth: m.borderWidth,
    radius: m.radius,
    // The thumb is the kit's 32 px square, as on a checkbox.
    trackHeight: 16,
    thumbSize: 32,
  );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/progress/neo_progress_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

NeoStyleLayers<NeoProgressStyle> _layers(
  BuildContext context,
  NeoProgressStyle? style,
) {
  final neo = context.neo;
  return NeoStyleLayers<NeoProgressStyle>([
    style,
    neo.progress,
    _defaults(neo),
  ]);
}

/// A bordered bar that fills from the start as [value] goes from 0 to 1.
///
/// With [value] null it is indeterminate: a block slides along it, for
/// work of unknown length (it stands still when animations are off).
/// Screen readers read [semanticLabel] and the percentage.
///
/// The look comes from [style], then `NeoThemeData.progress`, then
/// defaults derived from the theme.
class NeoProgressBar extends StatefulWidget {
  /// Creates a progress bar.
  const NeoProgressBar({
    required this.value,
    required this.semanticLabel,
    super.key,
    this.style,
  });

  /// The part done, from 0 to 1; null for indeterminate.
  final double? value;

  /// Label for screen readers.
  final String semanticLabel;

  /// Overrides the theme's progress style.
  final NeoProgressStyle? style;

  @override
  State<NeoProgressBar> createState() => _NeoProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, ifNull: 'indeterminate'));
  }
}

class _NeoProgressBarState extends State<NeoProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(NeoProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _run();
  }

  void _run() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value != null || still) {
      _slide.stop();
    } else if (!_slide.isAnimating) {
      _slide.repeat();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = _layers(context, widget.style);
    final value = widget.value?.clamp(0.0, 1.0);
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final fill = ColoredBox(color: layers.value((s) => s.fillColor));
    final Widget bar;
    if (value != null) {
      bar = FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: value,
        heightFactor: 1,
        child: fill,
      );
    } else {
      // A third of the bar slides in from the start and out at the end.
      bar = AnimatedBuilder(
        animation: _slide,
        builder: (context, child) => FractionallySizedBox(
          alignment: AlignmentDirectional(-1 + 2 * _slideAt(_slide.value), 0),
          widthFactor: 1 / 3,
          heightFactor: 1,
          child: child,
        ),
        child: fill,
      );
    }
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: Container(
        height: layers.value((s) => s.height),
        decoration: BoxDecoration(
          color: layers.value((s) => s.trackColor),
          border: Border.all(
            color: layers.value((s) => s.borderColor),
            width: borderWidth,
          ),
          borderRadius: radius > 0 ? BorderRadius.circular(radius) : null,
        ),
        child: ClipRect(child: bar),
      ),
    );
  }

  // With animations off, the block rests in the middle.
  double _slideAt(double t) => _slide.isAnimating ? t : 0.5;
}

/// A row of squares, one per step: the done ones filled, the current one
/// in the fill color, the upcoming ones empty.
///
/// Screen readers read [semanticLabel] and "step N of M". The look comes
/// from [style], then `NeoThemeData.progress`, then defaults derived from
/// the theme.
class NeoStepsProgress extends StatelessWidget {
  /// Creates a steps progress.
  const NeoStepsProgress({
    required this.total,
    required this.current,
    required this.semanticLabel,
    super.key,
    this.style,
  }) : assert(total > 0, 'total must be positive'),
       assert(current >= 0, 'current must not be negative');

  /// The number of steps.
  final int total;

  /// The index of the current step, from 0; [total] when all are done.
  final int current;

  /// Label for screen readers.
  final String semanticLabel;

  /// Overrides the theme's progress style.
  final NeoProgressStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = _layers(context, style);
    final gap = layers.value((s) => s.gap);
    final radius = layers.value((s) => s.radius);
    final border = Border.all(
      color: layers.value((s) => s.borderColor),
      width: layers.value((s) => s.thinBorderWidth),
    );
    return Semantics(
      label: semanticLabel,
      value: 'step ${(current + 1).clamp(1, total)} of $total',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: Container(
                  height: layers.value((s) => s.stepHeight),
                  decoration: BoxDecoration(
                    color: i < current
                        ? layers.value((s) => s.doneColor)
                        : i == current
                        ? layers.value((s) => s.fillColor)
                        : layers.value((s) => s.trackColor),
                    border: border,
                    borderRadius: radius > 0
                        ? BorderRadius.circular(radius)
                        : null,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('total', total))
      ..add(IntProperty('current', current));
  }
}

/// Three squares lit in turn: work going on, of unknown length. With
/// animations off, the middle one stays lit.
///
/// Screen readers read [semanticLabel]. The look comes from [style], then
/// `NeoThemeData.progress`, then defaults derived from the theme.
class NeoSpinner extends StatefulWidget {
  /// Creates a spinner.
  const NeoSpinner({required this.semanticLabel, super.key, this.style});

  /// Label for screen readers, such as "Loading".
  final String semanticLabel;

  /// Overrides the theme's progress style.
  final NeoProgressStyle? style;

  @override
  State<NeoSpinner> createState() => _NeoSpinnerState();
}

class _NeoSpinnerState extends State<NeoSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layers = _layers(context, widget.style);
    final size = layers.value((s) => s.spinnerSize);
    final gap = layers.value((s) => s.gap);
    final radius = layers.value((s) => s.radius);
    final border = Border.all(
      color: layers.value((s) => s.borderColor),
      width: layers.value((s) => s.thinBorderWidth),
    );
    return Semantics(
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) {
            final lit = _turn.isAnimating ? (_turn.value * 3).floor() % 3 : 1;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: i == lit
                          ? layers.value((s) => s.activeColor)
                          : layers.value((s) => s.trackColor),
                      border: border,
                      borderRadius: radius > 0
                          ? BorderRadius.circular(radius)
                          : null,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

NeoProgressStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoProgressStyle(
    trackColor: c.surface,
    fillColor: c.primary,
    doneColor: c.inverse,
    activeColor: c.accent,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    thinBorderWidth: m.borderWidthThin,
    radius: m.radius,
    height: 16,
    stepHeight: 12,
    gap: neo.spacing.xxs,
    spinnerSize: 14,
  );
}

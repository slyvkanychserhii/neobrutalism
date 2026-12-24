import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/wizard/neo_step_indicator_style.dart';

/// Steps in a row, as at the top of a wizard: a numbered square marker
/// for each, joined by a line, with its title under it.
///
/// The steps before [currentStep] are done and show a check; the current
/// one is in the accent with a shadow, as `NeoTimeline`'s; the ones after
/// it are empty, their titles muted. The line from a done step is solid.
///
/// With [onStepTapped] a done step is a button that goes back to it; the
/// others cannot be pressed. Screen readers read each step as its title
/// and its place ("step 2 of 4"), and [stateLabels]' word for its state.
class NeoStepIndicator extends StatelessWidget {
  /// Creates a step indicator.
  const NeoStepIndicator({
    required this.titles,
    required this.currentStep,
    super.key,
    this.onStepTapped,
    this.stateLabels = const NeoStepStateLabels(),
    this.style,
  }) : assert(currentStep >= 0, 'currentStep must not be negative');

  /// The steps' titles, from the start; an empty one shows no title.
  final List<String> titles;

  /// The step being done; the length of [titles] when all are done.
  final int currentStep;

  /// Called with a done step when it is pressed.
  final ValueChanged<int>? onStepTapped;

  /// The words screen readers say about the steps.
  final NeoStepStateLabels stateLabels;

  /// Overrides the theme's step indicator style.
  final NeoStepIndicatorStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      currentStep <= titles.length,
      'currentStep must be a step, or the length when all are done',
    );
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoStepIndicatorStyle>([
      style,
      neo.stepIndicator,
      neoStepIndicatorDefaults(neo),
    ]);
    final size = layers.value((s) => s.markerSize);
    final shadow = layers.value((s) => s.shadowOffset);
    final lineWidth = layers.value((s) => s.lineWidth);
    final count = titles.length;
    final titleStyle = layers.value((s) => s.titleStyle);

    Widget line({required bool visible, required bool done}) => Expanded(
      child: Padding(
        padding: EdgeInsets.only(top: (size - lineWidth) / 2),
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: lineWidth,
            width: double.infinity,
            child: visible
                ? ColoredBox(
                    color: done
                        ? layers.value((s) => s.doneLineColor)
                        : layers.value((s) => s.lineColor),
                  )
                : null,
          ),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: size + shadow.dy.abs(),
                  // The line runs under the markers, to their centers.
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            line(visible: i > 0, done: i - 1 < currentStep),
                            line(visible: i < count - 1, done: i < currentStep),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: _Marker(
                          index: i,
                          count: count,
                          state: i < currentStep
                              ? _State.done
                              : i == currentStep
                              ? _State.current
                              : _State.upcoming,
                          title: titles[i],
                          labels: stateLabels,
                          onPressed: onStepTapped == null || i >= currentStep
                              ? null
                              : () => onStepTapped!(i),
                          style: layers,
                        ),
                      ),
                    ],
                  ),
                ),
                if (titles[i].isNotEmpty) ...[
                  SizedBox(height: layers.value((s) => s.titleGap)),
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        titles[i],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: titleStyle.copyWith(
                          color: i > currentStep
                              ? layers.value((s) => s.upcomingTitleColor)
                              : layers.value((s) => s.titleColor),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', titles.length))
      ..add(IntProperty('currentStep', currentStep));
  }
}

/// The words screen readers say about the steps of a [NeoStepIndicator].
@immutable
class NeoStepStateLabels {
  /// Creates the words, English by default.
  const NeoStepStateLabels({
    this.done = 'done',
    this.current = 'current',
    this.upcoming = 'upcoming',
  });

  /// Said of a step behind the current one.
  final String done;

  /// Said of the current step.
  final String current;

  /// Said of a step ahead of the current one.
  final String upcoming;

  /// The step's place: "Step 2 of 4" by default.
  String formatStep(int step, int count) => 'Step $step of $count';
}

enum _State { done, current, upcoming }

class _Marker extends StatelessWidget {
  const _Marker({
    required this.index,
    required this.count,
    required this.state,
    required this.title,
    required this.labels,
    required this.onPressed,
    required this.style,
  });

  final int index;
  final int count;
  final _State state;
  final String title;
  final NeoStepStateLabels labels;
  final VoidCallback? onPressed;
  final NeoStyleLayers<NeoStepIndicatorStyle> style;

  Widget _body(BuildContext context, Set<WidgetState> states) {
    final metrics = context.neo.metrics;
    final size = style.value((s) => s.markerSize);
    final shadow = style.value((s) => s.shadowOffset);
    final borderWidth = style.value((s) => s.borderWidth);
    final number = style.value((s) => s.numberStyle);
    final Widget marker;
    switch (state) {
      case _State.done:
        marker = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: style.resolve((s) => s.doneColor, states),
            border: Border.all(
              color: style.value((s) => s.borderColor),
              width: borderWidth,
            ),
          ),
          child: Icon(
            NeoIcons.check,
            size: size * 0.65,
            color: style.value((s) => s.onDoneColor),
          ),
        );
      case _State.current:
        marker = NeoSurface(
          color: style.value((s) => s.currentColor),
          borderColor: style.value((s) => s.borderColor),
          borderWidth: borderWidth,
          shadowColor: style.value((s) => s.shadowColor),
          shadowOffset: shadow,
          child: SizedBox.square(
            dimension: size - 2 * borderWidth,
            child: Center(
              child: Text(
                '${index + 1}',
                style: number.copyWith(
                  color: style.value((s) => s.onCurrentColor),
                ),
              ),
            ),
          ),
        );
      case _State.upcoming:
        marker = Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: style.value((s) => s.upcomingColor),
            border: Border.all(
              color: style.value((s) => s.upcomingBorderColor),
              width: borderWidth,
            ),
          ),
          child: Text(
            '${index + 1}',
            style: number.copyWith(
              color: style.value((s) => s.onUpcomingColor),
            ),
          ),
        );
    }
    final ring = metrics.focusRingGap + metrics.focusRingWidth;
    // Every marker keeps the current one's room for its shadow, so that
    // their bodies line up; the room is on both sides, to center them.
    return Padding(
      padding: EdgeInsetsDirectional.only(start: shadow.dx.abs()),
      child: SizedBox(
        width: size + shadow.dx.abs(),
        height: size + shadow.dy.abs(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.directional(
              textDirection: Directionality.of(context),
              start: 0,
              top: 0,
              child: marker,
            ),
            if (states.contains(WidgetState.focused))
              Positioned.directional(
                textDirection: Directionality.of(context),
                start: -ring,
                top: -ring,
                width: size + 2 * ring,
                height: size + 2 * ring,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: style.value((s) => s.focusColor),
                      width: metrics.focusRingWidth,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = [
      labels.formatStep(index + 1, count),
      if (title.isNotEmpty) title,
    ].join(', ');
    final value = switch (state) {
      _State.done => labels.done,
      _State.current => labels.current,
      _State.upcoming => labels.upcoming,
    };
    final onPressed = this.onPressed;
    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        value: value,
        selected: state == _State.current,
        child: ExcludeSemantics(
          child: Builder(builder: (context) => _body(context, const {})),
        ),
      );
    }
    return NeoInteraction(
      onPressed: onPressed,
      semanticLabel: label,
      semanticValue: value,
      excludeSemantics: true,
      builder: _body,
    );
  }
}

/// The built-in step indicator style for [neo]: the timeline's markers,
/// numbered.
@visibleForTesting
NeoStepIndicatorStyle neoStepIndicatorDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  final muted = Color.lerp(c.surface, c.border, 0.3)!;
  return NeoStepIndicatorStyle(
    markerSize: 32,
    doneColor: WidgetStateProperty.fromMap({
      WidgetState.hovered | WidgetState.pressed | WidgetState.focused:
          c.primary,
      WidgetState.any: c.inverse,
    }),
    onDoneColor: c.onInverse,
    currentColor: c.accent,
    onCurrentColor: c.onAccent,
    upcomingColor: c.surface,
    onUpcomingColor: c.onSurfaceMuted,
    upcomingBorderColor: muted,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    lineColor: muted,
    doneLineColor: c.border,
    lineWidth: m.borderWidth,
    numberStyle: t.title.copyWith(fontSize: 16, height: 1),
    titleColor: c.onBackground,
    upcomingTitleColor: c.onSurfaceMuted,
    titleStyle: t.caption.copyWith(fontWeight: FontWeight.w700),
    titleGap: s.xs,
    focusColor: c.focus,
  );
}

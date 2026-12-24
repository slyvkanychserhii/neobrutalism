import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/timeline/neo_timeline_style.dart';

/// Where a step of a [NeoTimeline] stands.
enum NeoTimelineState {
  /// Behind: a check on the inverse color.
  done,

  /// Now: an arrow on the accent, with a shadow.
  current,

  /// Ahead: an empty square, the title muted.
  upcoming,
}

/// One step of a [NeoTimeline].
@immutable
class NeoTimelineItem {
  /// Creates a step.
  const NeoTimelineItem({
    required this.title,
    this.subtitle,
    this.state = NeoTimelineState.upcoming,
  });

  /// The step's name.
  final String title;

  /// A line under the title, such as a date.
  final String? subtitle;

  /// Where the step stands.
  final NeoTimelineState state;
}

/// Steps one under another, as milestones or a day's plan, as neo_ui's
/// timeline: a square marker for each, joined by a line, with the title
/// and subtitle beside it. The marker says where the step stands: a check
/// when done, an arrow on the accent when current, empty when upcoming;
/// the line from a done step is solid, from the others muted.
///
/// Screen readers read each step as its title, subtitle and state, in
/// [stateLabels]' words.
class NeoTimeline extends StatelessWidget {
  /// Creates a timeline.
  const NeoTimeline({
    required this.items,
    super.key,
    this.stateLabels = const {
      NeoTimelineState.done: 'done',
      NeoTimelineState.current: 'current',
      NeoTimelineState.upcoming: 'upcoming',
    },
    this.style,
  });

  /// The steps, from the top.
  final List<NeoTimelineItem> items;

  /// The words screen readers say for each state.
  final Map<NeoTimelineState, String> stateLabels;

  /// Overrides the theme's timeline style.
  final NeoTimelineStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTimelineStyle>([
      style,
      neo.timeline,
      neoTimelineDefaults(neo),
    ]);
    final size = layers.value((s) => s.markerSize);
    final shadow = layers.value((s) => s.shadowOffset);
    // Room for the current marker's shadow beside every marker, so the
    // line and the texts line up.
    final room = size + shadow.dx.abs();
    final lineWidth = layers.value((s) => s.lineWidth);
    final spacing = layers.value((s) => s.spacing);
    final subtitleStyle = layers
        .value((s) => s.subtitleStyle)
        .copyWith(color: layers.value((s) => s.subtitleColor));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          MergeSemantics(
            child: Semantics(
              value: stateLabels[items[i].state],
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: room,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Marker(
                            state: items[i].state,
                            size: size,
                            style: layers,
                          ),
                          if (i < items.length - 1)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: (size - lineWidth) / 2,
                                ),
                                child: SizedBox(
                                  width: lineWidth,
                                  child: ColoredBox(
                                    color:
                                        items[i].state == NeoTimelineState.done
                                        ? layers.value((s) => s.doneLineColor)
                                        : layers.value((s) => s.lineColor),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: layers.value((s) => s.gap)),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 2,
                          bottom: i < items.length - 1 ? spacing : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              items[i].title,
                              style: layers
                                  .value((s) => s.titleStyle)
                                  .copyWith(
                                    color:
                                        items[i].state ==
                                            NeoTimelineState.upcoming
                                        ? layers.value(
                                            (s) => s.upcomingTitleColor,
                                          )
                                        : layers.value((s) => s.titleColor),
                                  ),
                            ),
                            if (items[i].subtitle case final subtitle?)
                              Text(subtitle, style: subtitleStyle),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.state, required this.size, required this.style});

  final NeoTimelineState state;
  final double size;
  final NeoStyleLayers<NeoTimelineStyle> style;

  @override
  Widget build(BuildContext context) {
    final borderWidth = style.value((s) => s.borderWidth);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    switch (state) {
      case NeoTimelineState.done:
        return Container(
          width: size,
          height: size,
          color: style.value((s) => s.doneColor),
          child: Icon(
            NeoIcons.check,
            size: size * 0.7,
            color: style.value((s) => s.onDoneColor),
          ),
        );
      case NeoTimelineState.current:
        return NeoSurface(
          color: style.value((s) => s.currentColor),
          borderColor: style.value((s) => s.borderColor),
          borderWidth: borderWidth,
          shadowColor: style.value((s) => s.shadowColor),
          shadowOffset: style.value((s) => s.shadowOffset),
          child: SizedBox.square(
            dimension: size - 2 * borderWidth,
            child: Icon(
              rtl ? NeoIcons.arrowBack : NeoIcons.arrowForward,
              size: size * 0.6,
              color: style.value((s) => s.onCurrentColor),
            ),
          ),
        );
      case NeoTimelineState.upcoming:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: style.value((s) => s.upcomingColor),
            border: Border.all(
              color: style.value((s) => s.upcomingBorderColor),
              width: borderWidth,
            ),
          ),
        );
    }
  }
}

/// The built-in timeline style for [neo]: neo_ui's markers, 28 square.
@visibleForTesting
NeoTimelineStyle neoTimelineDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  final muted = Color.lerp(c.surface, c.border, 0.3)!;
  return NeoTimelineStyle(
    markerSize: 28,
    doneColor: c.inverse,
    onDoneColor: c.onInverse,
    currentColor: c.accent,
    onCurrentColor: c.onAccent,
    upcomingColor: c.surface,
    upcomingBorderColor: muted,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    lineColor: muted,
    doneLineColor: c.border,
    lineWidth: m.borderWidth,
    titleColor: c.onBackground,
    upcomingTitleColor: c.onSurfaceMuted,
    titleStyle: t.bodyStrong,
    subtitleColor: c.onSurfaceMuted,
    subtitleStyle: t.caption,
    gap: s.sm,
    spacing: s.lg,
  );
}

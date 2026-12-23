import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/segmented/neo_segmented_control_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// One choice of a [NeoSegmentedControl].
@immutable
class NeoSegment<T> {
  /// Creates a segment. It needs a [label], an [icon] or both.
  const NeoSegment({
    required this.value,
    this.label,
    this.icon,
    this.enabled = true,
    this.semanticLabel,
  }) : assert(
         label != null || icon != null,
         'A segment needs a label or an icon',
       );

  /// The value [NeoSegmentedControl.onChanged] gets when it is chosen.
  final T value;

  /// Text of the segment.
  final String? label;

  /// Icon before the label, or alone.
  final IconData? icon;

  /// Whether it can be chosen.
  final bool enabled;

  /// Label for screen readers; needed for a segment with only an icon.
  final String? semanticLabel;
}

/// A row of two to a handful of choices in one bordered bar with a hard
/// shadow, one of them chosen: a compact stand-in for a group of radios.
///
/// The chosen segment, the one whose value is [value], takes the inverse
/// colors; none is when [value] matches none. A tap, Enter or Space on a
/// segment calls [onChanged] with its value; the control does not change
/// [value] itself. Tab moves between the segments. It is disabled when
/// [onChanged] is null; a segment alone with [NeoSegment.enabled].
///
/// The segments are as wide as the widest of them, and the bar as wide as
/// they are, unless it is given a width (in a stretched column, say),
/// which they then share. Labels wrap when it is too narrow.
///
/// Its look comes from [style], then `NeoThemeData.segmentedControl`, then
/// defaults derived from the theme.
class NeoSegmentedControl<T> extends StatelessWidget {
  /// Creates a segmented control.
  const NeoSegmentedControl({
    required this.segments,
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticLabel,
    this.style,
    this.enableFeedback = true,
  });

  /// The choices, from start to end.
  final List<NeoSegment<T>> segments;

  /// The value of the chosen segment.
  final T? value;

  /// Called with the value of a segment when it is chosen; disabled when
  /// null.
  final ValueChanged<T>? onChanged;

  /// Label of the group for screen readers.
  final String? semanticLabel;

  /// Overrides the theme's segmented control style.
  final NeoSegmentedControlStyle? style;

  /// Whether choosing plays a selection click haptic.
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoSegmentedControlStyle>([
      style,
      neo.segmentedControl,
      _defaults(neo),
    ]);
    final onChanged = this.onChanged;
    final barStates = <WidgetState>{
      if (onChanged == null) WidgetState.disabled,
    };
    final borderWidth = layers.value((s) => s.borderWidth);
    final border = layers.resolve((s) => s.borderColor, barStates);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final line = SizedBox(
      width: borderWidth,
      child: ColoredBox(color: border),
    );

    final children = <Widget>[];
    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      if (i > 0) children.add(line);
      final enabled = onChanged != null && segment.enabled;
      children.add(
        Expanded(
          child: _Segment(
            segment: segment,
            selected: segment.value == value,
            onPressed: enabled ? () => onChanged(segment.value) : null,
            layers: layers,
            enableFeedback: enableFeedback,
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: NeoSurface(
        color: const Color(0x00000000),
        borderColor: border,
        shadowColor: layers.resolve((s) => s.shadowColor, barStates),
        shadowOffset: layers.resolve((s) => s.shadowOffset, barStates),
        shadowSpace: restingShadow,
        borderWidth: borderWidth,
        radius: layers.value((s) => s.radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            math.max(0, layers.value((s) => s.radius) - borderWidth),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                0,
                layers.value((s) => s.height) - 2 * borderWidth,
              ),
            ),
            // As wide as the widest segment times their number, unless the
            // bar is given its width; as high as the highest.
            child: IntrinsicWidth(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('segments', segments.length))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.onPressed,
    required this.layers,
    required this.enableFeedback,
  });

  final NeoSegment<T> segment;
  final bool selected;
  final VoidCallback? onPressed;
  final NeoStyleLayers<NeoSegmentedControlStyle> layers;
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final label = segment.label;
    final icon = segment.icon;
    final uppercase = layers.value((s) => s.uppercase);
    return NeoInteraction(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enableFeedback: enableFeedback,
      semanticLabel: segment.semanticLabel,
      builder: (context, states) {
        final foreground = layers.resolve((s) => s.foregroundColor, states);
        final content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: layers.value((s) => s.iconSize),
                color: foreground,
              ),
            if (icon != null && label != null)
              SizedBox(width: layers.value((s) => s.gap)),
            if (label != null)
              Flexible(
                child: Text(
                  uppercase ? label.toUpperCase() : label,
                  textAlign: TextAlign.center,
                  style: layers
                      .value((s) => s.textStyle)
                      .copyWith(color: foreground),
                ),
              ),
          ],
        );
        final ring = neo.metrics.focusRingWidth;
        final gap = neo.metrics.focusRingGap;
        return ColoredBox(
          color: layers.resolve((s) => s.backgroundColor, states),
          child: Stack(
            children: [
              Padding(
                padding: layers.value((s) => s.padding),
                child: Center(child: content),
              ),
              // The focus ring sits inside the segment: outside, it would
              // lie on the bar's border and its neighbours.
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(gap),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: layers.resolve((s) => s.focusColor, states),
                          width: ring,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

NeoSegmentedControlStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoSegmentedControlStyle(
    // Chosen: the inverse colors, as a chosen chip. Hovered or pressed:
    // the primary colors, which differ from the chosen ones in both
    // themes (the inverse is the accent in the dark one).
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled & WidgetState.selected: c.onDisabled,
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.inverse,
      WidgetState.hovered | WidgetState.pressed: c.primary,
      WidgetState.any: c.surface,
    }),
    foregroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled & WidgetState.selected: c.disabled,
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onInverse,
      WidgetState.hovered | WidgetState.pressed: c.onPrimary,
      WidgetState.any: c.onSurface,
    }),
    // On a chosen segment the ring takes its text color: the focus color
    // can be the very color of the chosen fill (lime, in the dark theme).
    focusColor: WidgetStateProperty.fromMap({
      WidgetState.selected: c.onInverse,
      WidgetState.any: c.focus,
    }),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: WidgetStateProperty.fromMap({
      WidgetState.disabled: Offset.zero,
      WidgetState.any: m.shadowOffsetSmall,
    }),
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.xs),
    // With the small shadow below it, exactly the tap target.
    height: math.max(0, m.minTapTarget - m.shadowOffsetSmall.dy.abs()),
    iconSize: 20,
    gap: s.xs,
    textStyle: neo.typography.label,
    uppercase: true,
  );
}

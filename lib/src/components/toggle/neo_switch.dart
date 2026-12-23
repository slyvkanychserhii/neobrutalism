import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/toggle/toggle_core.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/switch/neo_switch_style.dart';

/// A switch: a track with a square thumb inside it, at the start
/// with a cross (off) or at the end with a check mark (on), so the state
/// reads without color. The thumb jumps, like every press in the kit.
///
/// A tap calls `onChanged(!value)`; the switch does not change [value]
/// itself. With [label] the whole row toggles and the label wraps.
///
/// Its look comes from [style], then `NeoThemeData.switchStyle`, then
/// defaults derived from the theme.
class NeoSwitch extends StatelessWidget {
  /// Creates a switch.
  const NeoSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.label,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; disabled when null.
  final ValueChanged<bool>? onChanged;

  /// Text after the track.
  final String? label;

  /// Label for screen readers; needed when there is no [label].
  final String? semanticLabel;

  /// Overrides the theme's switch style.
  final NeoSwitchStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoSwitchStyle>([
      style,
      neo.switchStyle,
      _defaults(neo),
    ]);
    final width = layers.value((s) => s.width);
    final height = layers.value((s) => s.height);
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final innerWidth = math.max(0, width - 2 * borderWidth).toDouble();
    final innerHeight = math.max(0, height - 2 * borderWidth).toDouble();
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final thinBorder = neo.metrics.borderWidthThin;
    final thumb = math.max(0, innerHeight - 2 * _thumbInset).toDouble();
    final onChanged = this.onChanged;

    return NeoToggleFrame(
      on: value,
      onPressed: onChanged == null ? null : () => onChanged(!value),
      toggled: value,
      label: label,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      textStyle: layers.value((s) => s.textStyle),
      gap: layers.value((s) => s.gap),
      labelColor: (states) => layers.resolve((s) => s.labelColor, states),
      control: (states) {
        final border = layers.resolve((s) => s.borderColor, states);
        return NeoSurface(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          color: layers.resolve((s) => s.trackColor, states),
          borderColor: border,
          shadowColor: layers.resolve((s) => s.shadowColor, states),
          shadowOffset: layers.resolve((s) => s.shadowOffset, states),
          shadowSpace: restingShadow,
          borderWidth: borderWidth,
          radius: radius,
          // The thumb: a square inside the track, a little off its
          // border, with a thin border of its own.
          child: SizedBox(
            width: innerWidth,
            height: innerHeight,
            child: Padding(
              padding: const EdgeInsets.all(_thumbInset),
              child: Align(
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: SizedBox.square(
                  dimension: thumb,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: layers.resolve((s) => s.thumbColor, states),
                      border: Border.all(color: border, width: thinBorder),
                      borderRadius: BorderRadius.circular(
                        math.max(0, radius - borderWidth - _thumbInset),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        value ? NeoIcons.check : NeoIcons.close,
                        size: math.max(0, thumb - 2 * thinBorder - 4),
                        color: layers.resolve((s) => s.markColor, states),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// The gap between the track's border and the thumb.
const double _thumbInset = 2;

NeoSwitchStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoSwitchStyle(
    trackColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.primary,
      WidgetState.any: c.surface,
    }),
    // Off: a surface thumb with a cross; on: an accent thumb with a check
    // mark on a primary track.
    thumbColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.accent,
      WidgetState.any: c.surface,
    }),
    markColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.onSurface,
    }),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: neoToggleShadow(neo),
    labelColor: neoToggleLabelColor(neo),
    borderWidth: m.borderWidth,
    radius: m.radius,
    // The thumb is the square of a checkbox (32 px, a 24 px mark): 2 px
    // off the 3 px border, it needs 42; the width keeps neo_ui's shape.
    width: 76,
    height: 42,
    gap: neo.spacing.sm,
    textStyle: neo.typography.body,
  );
}

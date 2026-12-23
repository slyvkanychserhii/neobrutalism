import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/toggle/toggle_core.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/radio/neo_radio_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A radio button: one choice of a group, a circle with a dot.
///
/// It is selected when [value] equals [groupValue]. A tap on an unselected
/// radio calls `onChanged(value)`; on a selected one it does nothing,
/// unless [toggleable], which calls `onChanged(null)`. The radio does not
/// change [groupValue] itself. With [label] the whole row selects and the
/// label wraps.
///
/// Its look comes from [style], then `NeoThemeData.radio`, then defaults
/// derived from the theme.
class NeoRadio<T> extends StatelessWidget {
  /// Creates a radio button.
  const NeoRadio({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    super.key,
    this.toggleable = false,
    this.label,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  });

  /// The value this radio stands for.
  final T value;

  /// The selected value of the group.
  final T? groupValue;

  /// Called with [value] when chosen, or null when a [toggleable] radio is
  /// cleared; disabled when null.
  final ValueChanged<T?>? onChanged;

  /// Whether a tap on the selected radio clears the choice.
  final bool toggleable;

  /// Text after the circle.
  final String? label;

  /// Label for screen readers; needed when there is no [label].
  final String? semanticLabel;

  /// Overrides the theme's radio style.
  final NeoRadioStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  /// Whether this radio is the group's choice.
  bool get selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoRadioStyle>([
      style,
      neo.radio,
      _defaults(neo),
    ]);
    final size = layers.value((s) => s.size);
    final borderWidth = layers.value((s) => s.borderWidth);
    final inner = (size - 2 * borderWidth).clamp(0.0, size);
    final dot = layers.value((s) => s.dotSize).clamp(0.0, inner);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final onChanged = this.onChanged;

    return NeoToggleFrame(
      on: selected,
      onPressed: onChanged == null
          ? null
          : () {
              if (!selected) {
                onChanged(value);
              } else if (toggleable) {
                onChanged(null);
              }
            },
      checked: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      textStyle: layers.value((s) => s.textStyle),
      gap: layers.value((s) => s.gap),
      labelColor: (states) => layers.resolve((s) => s.labelColor, states),
      control: (states) => NeoSurface(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        color: layers.resolve((s) => s.backgroundColor, states),
        borderColor: layers.resolve((s) => s.borderColor, states),
        shadowColor: layers.resolve((s) => s.shadowColor, states),
        shadowOffset: layers.resolve((s) => s.shadowOffset, states),
        shadowSpace: restingShadow,
        borderWidth: borderWidth,
        radius: size / 2,
        child: SizedBox.square(
          dimension: inner,
          child: selected
              ? Center(
                  child: SizedBox.square(
                    dimension: dot,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: layers.resolve((s) => s.foregroundColor, states),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

NeoRadioStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoRadioStyle(
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.accent,
      WidgetState.any: c.surface,
    }),
    foregroundColor: EnabledOr(c.onAccent, c.onDisabled),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: neoToggleShadow(neo),
    labelColor: neoToggleLabelColor(neo),
    borderWidth: m.borderWidth,
    // As high as a checkbox and a switch.
    size: 32,
    dotSize: 12,
    gap: neo.spacing.sm,
    textStyle: neo.typography.body,
  );
}

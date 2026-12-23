import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/toggle/toggle_core.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/checkbox/neo_checkbox_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A checkbox: a square box with a check mark.
///
/// A tap calls [onChanged] with the next value; the checkbox does not
/// change [value] itself. With [tristate], [value] may be null, shown as a
/// dash ("partly checked"), and taps cycle false → true → null → false.
/// With [label] the whole row toggles and the label wraps.
///
/// Its look comes from [style], then `NeoThemeData.checkbox`, then
/// defaults derived from the theme.
class NeoCheckbox extends StatelessWidget {
  /// Creates a checkbox.
  const NeoCheckbox({
    required this.value,
    required this.onChanged,
    super.key,
    this.tristate = false,
    this.label,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : assert(tristate || value != null, 'Only a tristate value can be null.');

  /// Whether it is checked; null for partly checked when [tristate].
  final bool? value;

  /// Called with the next value; disabled when null.
  final ValueChanged<bool?>? onChanged;

  /// Whether [value] can be null.
  final bool tristate;

  /// Text after the box.
  final String? label;

  /// Label for screen readers; needed when there is no [label].
  final String? semanticLabel;

  /// Overrides the theme's checkbox style.
  final NeoCheckboxStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoCheckboxStyle>([
      style,
      neo.checkbox,
      _defaults(neo),
    ]);
    final size = layers.value((s) => s.size);
    final borderWidth = layers.value((s) => s.borderWidth);
    final inner = (size - 2 * borderWidth).clamp(0.0, size);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final onChanged = this.onChanged;

    return NeoToggleFrame(
      on: value ?? true,
      onPressed: onChanged == null ? null : () => onChanged(_next),
      checked: value ?? false,
      mixed: tristate && value == null ? true : null,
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
        radius: layers.value((s) => s.radius),
        // The mark is an icon 2 px smaller than the inside of the box, as
        // on the thumb of a switch, so a checked box and an on thumb match;
        // icons keep their own margin.
        child: SizedBox.square(
          dimension: inner,
          child: value == false
              ? null
              : Center(
                  child: Icon(
                    value == null ? NeoIcons.remove : NeoIcons.check,
                    size: (inner - 2).clamp(0.0, inner),
                    color: layers.resolve((s) => s.foregroundColor, states),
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
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

NeoCheckboxStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoCheckboxStyle(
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
    radius: m.radius,
    // As high as a switch, so a checked box and an on thumb match.
    size: 32,
    gap: neo.spacing.sm,
    textStyle: neo.typography.body,
  );
}

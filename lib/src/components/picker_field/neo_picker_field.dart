import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/text_field/text_field_defaults.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

/// A field that shows a value and opens a picker for it when pressed: the
/// box of the time and duration fields, for pickers of your own.
///
/// It looks like a `NeoTextField`, from [style], then
/// `NeoThemeData.textField`: [label] above the box, [helper] or [error]
/// below it, the value's [text] (or [hint] while there is none) and an
/// [icon] at its end. It is pressed as a button, and read as one, named by
/// [label] or [semanticLabel], with the text as its value. A null
/// [onPressed] disables it.
class NeoPickerField extends StatelessWidget {
  /// Creates a picker field.
  const NeoPickerField({
    required this.text,
    required this.icon,
    required this.onPressed,
    super.key,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value as text; null while there is none.
  final String? text;

  /// The widget at the end of the box, usually an icon.
  final Widget icon;

  /// Opens the picker; null disables the field.
  final VoidCallback? onPressed;

  /// Text above the box.
  final String? label;

  /// Text in the box while there is no [text].
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper]; puts the field in
  /// [WidgetState.error].
  final String? error;

  /// Widget before the text, usually an icon.
  final Widget? prefix;

  /// Label for screen readers when there is no [label].
  final String? semanticLabel;

  /// Focus node of the box; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Overrides the theme's text field style.
  final NeoTextFieldStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTextFieldStyle>([
      style,
      neo.textField,
      neoTextFieldDefaults(neo),
    ]);
    final gap = layers.value((s) => s.gap);
    final below = error ?? helper;
    final idle = {
      if (onPressed == null) WidgetState.disabled,
      if (error != null) WidgetState.error,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final label?) ...[
          ExcludeSemantics(
            child: Text(
              label,
              style: layers
                  .value((s) => s.labelStyle)
                  .copyWith(color: layers.resolve((s) => s.labelColor, idle)),
            ),
          ),
          SizedBox(height: gap),
        ],
        NeoInteraction(
          onPressed: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          semanticLabel: label ?? semanticLabel,
          semanticValue: text,
          semanticHint: [
            if (text == null && hint != null) hint!,
            ?below,
          ].join('\n'),
          excludeSemantics: true,
          builder: (context, states) => _box(neo.spacing.xs, layers, {
            ...states,
            if (error != null) WidgetState.error,
          }),
        ),
        if (below != null) ...[
          SizedBox(height: gap),
          ExcludeSemantics(
            child: Text(
              below,
              style: layers
                  .value((s) => s.helperStyle)
                  .copyWith(color: layers.resolve((s) => s.helperColor, idle)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _box(
    double spacing,
    NeoStyleLayers<NeoTextFieldStyle> layers,
    Set<WidgetState> states,
  ) {
    Color color(WidgetStateProperty<Color?>? Function(NeoTextFieldStyle) get) =>
        layers.resolve(get, states);
    final borderWidth = layers.value((s) => s.borderWidth);
    final minHeight = layers.value((s) => s.minHeight);
    final padding = layers.value((s) => s.padding);
    final foreground = color((s) => s.foregroundColor);
    final prefix = this.prefix;
    return NeoSurface(
      focused: states.contains(WidgetState.focused),
      // Pressed into its shadow while held, as a button.
      pressed: states.contains(WidgetState.pressed),
      color: color((s) => s.backgroundColor),
      foregroundColor: foreground,
      borderColor: color((s) => s.borderColor),
      shadowColor: color((s) => s.shadowColor),
      shadowOffset: layers.resolve((s) => s.shadowOffset, states),
      shadowSpace: layers.resolve((s) => s.shadowOffset, const {}),
      borderWidth: borderWidth,
      radius: layers.value((s) => s.radius),
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            0,
            minHeight - 2 * borderWidth - padding.vertical,
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            color: color((s) => s.iconColor),
            size: layers.value((s) => s.iconSize),
          ),
          child: DefaultTextStyle.merge(
            style: layers.value((s) => s.textStyle).copyWith(color: foreground),
            child: Row(
              children: [
                if (prefix != null) ...[prefix, SizedBox(width: spacing)],
                Expanded(
                  child: Text(
                    text ?? hint ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text == null
                        ? TextStyle(color: color((s) => s.hintColor))
                        : null,
                  ),
                ),
                SizedBox(width: spacing),
                icon,
              ],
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
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('error', error, defaultValue: null));
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/theme/button/neo_button_style.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// The main button: a bordered box with a hard shadow that presses into its
/// shadow.
///
/// Give it a [label] (shown in upper case by default, read as written) or
/// any [child]. [icon] and [trailingIcon] sit next to the label.
///
/// The variant is chosen by the constructor: [NeoButton.new] (primary),
/// [NeoButton.secondary], [NeoButton.accent] and [NeoButton.danger]. Change
/// the look with [style] or, for many buttons, with `NeoButtonThemeData`.
///
/// The button sizes to its content, never below `NeoMetrics.minTapTarget`.
/// To make it fill the width, give it tight constraints, e.g.
/// `SizedBox(width: double.infinity, child: NeoButton(...))`.
class NeoButton extends StatelessWidget {
  /// A primary button.
  const NeoButton({
    required this.onPressed,
    super.key,
    this.label,
    this.child,
    this.icon,
    this.trailingIcon,
    this.size = NeoButtonSize.medium,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
  }) : _variant = NeoButtonVariant.primary,
       assert(
         (label == null) != (child == null),
         'Pass exactly one of label and child.',
       );

  /// A secondary button, on the surface color.
  const NeoButton.secondary({
    required this.onPressed,
    super.key,
    this.label,
    this.child,
    this.icon,
    this.trailingIcon,
    this.size = NeoButtonSize.medium,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
  }) : _variant = NeoButtonVariant.secondary,
       assert(
         (label == null) != (child == null),
         'Pass exactly one of label and child.',
       );

  /// An accent button.
  const NeoButton.accent({
    required this.onPressed,
    super.key,
    this.label,
    this.child,
    this.icon,
    this.trailingIcon,
    this.size = NeoButtonSize.medium,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
  }) : _variant = NeoButtonVariant.accent,
       assert(
         (label == null) != (child == null),
         'Pass exactly one of label and child.',
       );

  /// A button for destructive actions.
  const NeoButton.danger({
    required this.onPressed,
    super.key,
    this.label,
    this.child,
    this.icon,
    this.trailingIcon,
    this.size = NeoButtonSize.medium,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
  }) : _variant = NeoButtonVariant.danger,
       assert(
         (label == null) != (child == null),
         'Pass exactly one of label and child.',
       );

  final NeoButtonVariant _variant;

  /// Called on tap, Enter, Space or a screen reader's activate action. The
  /// button is disabled when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Text of the button. Exactly one of [label] and [child] is given.
  final String? label;

  /// Custom content instead of [label]. It gets the button's text style,
  /// icon size and foreground color.
  final Widget? child;

  /// Widget before the label, usually an `Icon`.
  final Widget? icon;

  /// Widget after the label, usually an `Icon`.
  final Widget? trailingIcon;

  /// Height, padding and type size preset.
  final NeoButtonSize size;

  /// Overrides the theme for this button.
  final NeoButtonStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Controller for reading or driving the button's states.
  final WidgetStatesController? statesController;

  /// Whether activation plays a haptic click.
  final bool enableFeedback;

  /// Label for screen readers, read before the visible text.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final layers = NeoButtonLayers.of(
      neo: context.neo,
      theme: NeoButtonTheme.of(context),
      kind: NeoButtonKind.button,
      variant: _variant,
      size: size,
      style: style,
    );
    return NeoButtonCore(
      layers: layers,
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      semanticLabel: semanticLabel,
      child:
          child ??
          NeoButtonLabel(
            label: label!,
            uppercase: layers.value((s) => s.uppercase),
            gap: layers.value((s) => s.gap),
            icon: icon,
            trailingIcon: trailingIcon,
          ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeoButtonVariant>('variant', _variant))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: onPressed != null || onLongPress != null,
          ifFalse: 'disabled',
        ),
      )
      ..add(
        EnumProperty<NeoButtonSize>(
          'size',
          size,
          defaultValue: NeoButtonSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<NeoButtonStyle>('style', style, defaultValue: null),
      );
  }
}

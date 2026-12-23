import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/theme/button/neo_button_style.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// A square button with only an icon.
///
/// [semanticLabel] is required: it is what screen readers announce, since
/// the icon has no text.
///
/// [NeoIconButton.new] is secondary (surface color); [NeoIconButton.primary],
/// [NeoIconButton.accent] and [NeoIconButton.danger] use those colors. The
/// side is 44, 52 or 64 for [NeoButtonSize.small] (default), medium and
/// large, never below `NeoMetrics.minTapTarget`.
class NeoIconButton extends StatelessWidget {
  /// A secondary icon button, on the surface color.
  const NeoIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.size = NeoButtonSize.small,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : _variant = NeoButtonVariant.secondary;

  /// A primary icon button.
  const NeoIconButton.primary({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.size = NeoButtonSize.small,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : _variant = NeoButtonVariant.primary;

  /// An accent icon button.
  const NeoIconButton.accent({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.size = NeoButtonSize.small,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : _variant = NeoButtonVariant.accent;

  /// An icon button for destructive actions.
  const NeoIconButton.danger({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.size = NeoButtonSize.small,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : _variant = NeoButtonVariant.danger;

  final NeoButtonVariant _variant;

  /// The icon, usually an `Icon`. Its semantics are replaced by
  /// [semanticLabel].
  final Widget icon;

  /// What the button does, for screen readers.
  final String semanticLabel;

  /// Called on tap, Enter, Space or a screen reader's activate action. The
  /// button is disabled when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Side length preset.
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

  @override
  Widget build(BuildContext context) {
    return NeoButtonCore(
      layers: NeoButtonLayers.of(
        neo: context.neo,
        theme: NeoButtonTheme.of(context),
        kind: NeoButtonKind.icon,
        variant: _variant,
        size: size,
        style: style,
      ),
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      child: icon,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeoButtonVariant>('variant', _variant))
      ..add(StringProperty('semanticLabel', semanticLabel))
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
          defaultValue: NeoButtonSize.small,
        ),
      )
      ..add(
        DiagnosticsProperty<NeoButtonStyle>('style', style, defaultValue: null),
      );
  }
}

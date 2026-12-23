import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/button/neo_button_style.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// A text action with a thick underline, such as "SEE ALL".
///
/// Hover and press highlight it with the accent color. Its tappable area
/// is at least `NeoMetrics.minTapTarget` high, more than the text itself.
///
/// In a [NeoButtonStyle] for links, [NeoButtonStyle.borderWidth] is the
/// underline thickness and [NeoButtonStyle.foregroundColor] colors both
/// text and underline. Shadow and border colors are not used.
class NeoLinkButton extends StatelessWidget {
  /// Creates a link button.
  const NeoLinkButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.trailingIcon,
    this.style,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  });

  /// The text; shown in upper case by default, read as written.
  final String label;

  /// Called on tap, Enter, Space or a screen reader's activate action. The
  /// link is disabled when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Widget before the label.
  final Widget? icon;

  /// Widget after the label.
  final Widget? trailingIcon;

  /// Overrides the theme for this link.
  final NeoButtonStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Controller for reading or driving the link's states.
  final WidgetStatesController? statesController;

  /// Whether activation plays a haptic click.
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoButtonLayers.of(
      neo: neo,
      theme: NeoButtonTheme.of(context),
      kind: NeoButtonKind.link,
      variant: NeoButtonVariant.primary,
      size: NeoButtonSize.medium,
      style: style,
    );
    final minimum = layers.value((s) => s.minimumSize);
    final underline = layers.value((s) => s.borderWidth);
    final padding = layers.value((s) => s.padding);
    final textStyle = layers.value((s) => s.textStyle);
    final iconSize = layers.value((s) => s.iconSize);
    final label = NeoButtonLabel(
      label: this.label,
      uppercase: layers.value((s) => s.uppercase),
      gap: layers.value((s) => s.gap),
      icon: icon,
      trailingIcon: trailingIcon,
    );

    return NeoInteraction(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      builder: (context, states) {
        final foreground = layers.resolve((s) => s.foregroundColor, states);
        // The visible link is as small as its text; the box around it
        // keeps the tappable area at least minTapTarget.
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: math.max(minimum.width, neo.metrics.minTapTarget),
            minHeight: math.max(minimum.height, neo.metrics.minTapTarget),
          ),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: NeoSurface(
              focused: states.contains(WidgetState.focused),
              color: layers.resolve((s) => s.backgroundColor, states),
              foregroundColor: foreground,
              borderWidth: 0,
              radius: layers.value((s) => s.radius),
              shadowOffset: Offset.zero,
              padding: padding,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: foreground, width: underline),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: IconTheme.merge(
                    data: IconThemeData(size: iconSize, color: foreground),
                    child: DefaultTextStyle.merge(
                      style: textStyle.copyWith(color: foreground),
                      child: label,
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
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty(
          'enabled',
          value: onPressed != null || onLongPress != null,
          ifFalse: 'disabled',
        ),
      )
      ..add(
        DiagnosticsProperty<NeoButtonStyle>('style', style, defaultValue: null),
      );
  }
}

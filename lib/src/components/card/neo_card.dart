import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/card/neo_card_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A card: a bordered surface with a hard shadow that holds content.
///
/// Without [onPressed] and [onLongPress] it is a plain surface that does
/// not react to input. With either, the whole card becomes one control,
/// like a button: hover lifts it, a press moves it toward its shadow, and
/// it takes keyboard focus and screen reader actions.
///
/// Its look comes from [style], then `NeoThemeData.card`, then defaults
/// derived from the theme. Like every surface, its size includes room for
/// its shadow.
class NeoCard extends StatelessWidget {
  /// Creates a card.
  const NeoCard({
    required this.child,
    super.key,
    this.onPressed,
    this.onLongPress,
    this.style,
    this.clipBehavior = Clip.none,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
  });

  /// Content inside the border and padding.
  final Widget child;

  /// Makes the card a control, called on tap, Enter, Space or a screen
  /// reader's activate action.
  final VoidCallback? onPressed;

  /// Makes the card a control, called on long press.
  final VoidCallback? onLongPress;

  /// Overrides the theme's card style.
  final NeoCardStyle? style;

  /// Whether to clip [child] to the inside of the border, e.g. for an
  /// image in a card with rounded corners.
  final Clip clipBehavior;

  /// See `NeoInteraction.focusNode`. Only used by an interactive card.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  /// Label for screen readers; [child]'s text is still read.
  final String? semanticLabel;

  /// Whether the card reacts to input.
  bool get interactive => onPressed != null || onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoCardStyle>([
      style,
      neo.card,
      _defaults(neo),
    ]);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final padding = layers.value((s) => s.padding);
    final textStyle = layers.value((s) => s.textStyle);

    Widget surface(Set<WidgetState> states) {
      final foreground = layers.resolve((s) => s.foregroundColor, states);
      return NeoSurface(
        pressed: states.contains(WidgetState.pressed),
        focused: states.contains(WidgetState.focused),
        color: layers.resolve((s) => s.backgroundColor, states),
        foregroundColor: foreground,
        borderColor: layers.resolve((s) => s.borderColor, states),
        shadowColor: layers.resolve((s) => s.shadowColor, states),
        shadowOffset: layers.resolve((s) => s.shadowOffset, states),
        shadowSpace: restingShadow,
        borderWidth: borderWidth,
        radius: radius,
        padding: padding,
        clipBehavior: clipBehavior,
        child: DefaultTextStyle.merge(
          style: textStyle.copyWith(color: foreground),
          child: child,
        ),
      );
    }

    if (!interactive) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: surface(const {}),
      );
    }
    return NeoInteraction(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      semanticLabel: semanticLabel,
      builder: (context, states) => surface(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('interactive', value: interactive, ifTrue: 'interactive'),
      )
      ..add(
        DiagnosticsProperty<NeoCardStyle>('style', style, defaultValue: null),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.none,
        ),
      );
  }
}

NeoCardStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final offset = m.shadowOffset;
  // Hover lifts the card 2 px further from its shadow.
  final lifted = offset + Offset(offset.dx.sign * 2, offset.dy.sign * 2);
  return NeoCardStyle(
    backgroundColor: WidgetStatePropertyAll(c.surface),
    foregroundColor: WidgetStatePropertyAll(c.onSurface),
    borderColor: WidgetStatePropertyAll(c.border),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: WidgetStateProperty.fromMap({
      // A press moves by the resting shadow, hovered or not.
      WidgetState.pressed: offset,
      WidgetState.hovered: lifted,
      WidgetState.any: offset,
    }),
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.all(neo.spacing.md),
    textStyle: neo.typography.body,
  );
}

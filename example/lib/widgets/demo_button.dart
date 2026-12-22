import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// A pressable box built only from the primitives, until `NeoButton`
/// exists.
class DemoButton extends StatelessWidget {
  const DemoButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.onLongPress,
    this.color,
    this.foregroundColor,
    this.radius,
    this.shadowOffset,
    this.selected,
  });

  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? foregroundColor;
  final double? radius;
  final Offset? shadowOffset;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    return NeoInteraction(
      onPressed: onPressed,
      onLongPress: onLongPress,
      selected: selected,
      builder: (context, states, press) {
        final disabled = states.contains(WidgetState.disabled);
        final isSelected = states.contains(WidgetState.selected);
        final hovered = states.contains(WidgetState.hovered);
        final fill = disabled
            ? c.disabled
            : isSelected
            ? c.inverse
            : color ?? c.surface;
        final fg = disabled
            ? c.onDisabled
            : isSelected
            ? c.onInverse
            : foregroundColor ?? c.onSurface;
        final offset = shadowOffset ?? neo.metrics.shadowOffset;
        return NeoSurface(
          press: press,
          focused: states.contains(WidgetState.focused),
          color: fill,
          borderColor: disabled ? c.onDisabled : null,
          radius: radius,
          // Hover lifts the box a little higher.
          shadowOffset: disabled
              ? Offset.zero
              : hovered
              ? offset * 1.34
              : offset,
          padding: EdgeInsets.symmetric(
            horizontal: neo.spacing.lg,
            vertical: neo.spacing.sm,
          ),
          child: Text(
            label.toUpperCase(),
            style: neo.typography.button.copyWith(color: fg),
          ),
        );
      },
    );
  }
}

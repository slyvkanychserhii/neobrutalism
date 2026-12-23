import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

// Shared by the components that look like a text field. Not exported.

/// The built-in look of a text field, from the theme's colors and metrics:
/// the last source of `NeoTextField`, and of `NeoSelect`'s box.
NeoTextFieldStyle neoTextFieldDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final offset = m.shadowOffsetSmall;
  return NeoTextFieldStyle(
    backgroundColor: EnabledOr(c.surface, c.disabled),
    foregroundColor: EnabledOr(c.onSurface, c.onDisabled),
    hintColor: EnabledOr(c.onSurfaceMuted, c.onDisabled),
    borderColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.error: c.danger,
      WidgetState.any: c.border,
    }),
    shadowColor: WidgetStateProperty.fromMap({
      WidgetState.error: c.danger,
      WidgetState.any: c.shadow,
    }),
    shadowOffset: WidgetStateProperty.fromMap({
      WidgetState.disabled: Offset.zero,
      WidgetState.any: offset,
    }),
    iconColor: EnabledOr(c.onSurface, c.onDisabled),
    labelColor: EnabledOr(c.onBackground, c.onDisabled),
    helperColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.error: c.dangerText,
      WidgetState.any: c.onSurfaceMuted,
    }),
    cursorColor: c.onSurface,
    selectionColor: c.accent.withValues(alpha: 0.6),
    handleColor: c.accent,
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.xs),
    minHeight: 48,
    gap: s.xs,
    iconSize: 24,
    textStyle: neo.typography.body,
    labelStyle: neo.typography.label,
    helperStyle: neo.typography.caption,
  );
}

/// Marks the box of the `NeoTextField` below it (its border and fill,
/// without the label and the helper), for a menu that belongs to it: the
/// field gives the box [boxKey] and makes it the target of [link].
class NeoFieldAnchor extends InheritedWidget {
  /// Marks the box of the field in [child].
  const NeoFieldAnchor({
    required this.boxKey,
    required this.link,
    required super.child,
    super.key,
  });

  /// The key of the field's box.
  final GlobalKey boxKey;

  /// The link the box is the target of.
  final LayerLink link;

  /// The anchor for the field at [context], if any.
  static NeoFieldAnchor? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NeoFieldAnchor>();

  @override
  bool updateShouldNotify(NeoFieldAnchor oldWidget) =>
      boxKey != oldWidget.boxKey || link != oldWidget.link;
}

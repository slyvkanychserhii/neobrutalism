import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/divider/neo_divider_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A thick line that separates content, optionally with a [label] in the
/// middle ("OR", "YESTERDAY").
///
/// A horizontal divider fills the available width, so it needs bounded
/// width, as in a `Column`. [NeoDivider.vertical] fills the available
/// height, e.g. in a `Row` inside an `IntrinsicHeight` or with stretched
/// children.
///
/// Its look comes from [style], then `NeoThemeData.divider`, then defaults
/// derived from the theme.
class NeoDivider extends StatelessWidget {
  /// A horizontal divider.
  const NeoDivider({super.key, this.label, this.style})
    : axis = Axis.horizontal;

  /// A vertical divider.
  const NeoDivider.vertical({super.key, this.style})
    : axis = Axis.vertical,
      label = null;

  /// Direction of the line.
  final Axis axis;

  /// Text in the middle of a horizontal divider.
  final String? label;

  /// Overrides the theme's divider style.
  final NeoDividerStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoDividerStyle>([
      style,
      neo.divider,
      _defaults(neo),
    ]);
    final color = layers.value((s) => s.color);
    final thickness = layers.value((s) => s.thickness);
    final space = layers.value((s) => s.space);

    if (axis == Axis.vertical) {
      return SizedBox(
        width: space,
        child: Center(
          child: SizedBox(
            width: thickness,
            height: double.infinity,
            child: ColoredBox(color: color),
          ),
        ),
      );
    }

    final line = SizedBox(
      height: thickness,
      width: double.infinity,
      child: ColoredBox(color: color),
    );
    final label = this.label;
    if (label == null) {
      return SizedBox(
        height: space,
        child: Center(child: line),
      );
    }
    final uppercase = layers.value((s) => s.uppercase);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: space),
      child: Row(
        children: [
          Expanded(child: line),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: layers.value((s) => s.gap),
            ),
            child: Text(
              uppercase ? label.toUpperCase() : label,
              semanticsLabel: label,
              style: layers.value((s) => s.labelStyle),
            ),
          ),
          Expanded(child: line),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeoDividerStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

NeoDividerStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  return NeoDividerStyle(
    color: c.border,
    thickness: neo.metrics.borderWidth,
    space: neo.spacing.md,
    labelStyle: neo.typography.label.copyWith(color: c.onBackground),
    gap: neo.spacing.sm,
    uppercase: true,
  );
}

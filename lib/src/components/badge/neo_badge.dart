import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/badge/neo_badge_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

enum _Variant { primary, secondary, accent, danger }

/// A small label: a status, a tag or a count. It does not react to input.
///
/// Give [label] for text, [count] for a number (shown as "99+" past [max],
/// hidden at 0 or less), or neither for a dot. [icon] goes before the text.
///
/// With [child], the badge sits on the child's top-end corner, e.g. a
/// count on an icon; the child keeps its size. Without it, the badge
/// stands inline.
///
/// Variants follow the buttons: `NeoBadge()` is primary, then
/// [NeoBadge.secondary], [NeoBadge.accent] and [NeoBadge.danger]. The look
/// comes from [style], then `NeoThemeData.badge`, then the variant's
/// defaults.
class NeoBadge extends StatelessWidget {
  /// A primary badge.
  const NeoBadge({
    super.key,
    this.label,
    this.count,
    this.max = 99,
    this.icon,
    this.child,
    this.style,
    this.semanticLabel,
  }) : _variant = _Variant.primary,
       assert(label == null || count == null, 'Give label or count.');

  /// A badge on the surface color.
  const NeoBadge.secondary({
    super.key,
    this.label,
    this.count,
    this.max = 99,
    this.icon,
    this.child,
    this.style,
    this.semanticLabel,
  }) : _variant = _Variant.secondary,
       assert(label == null || count == null, 'Give label or count.');

  /// An accent badge.
  const NeoBadge.accent({
    super.key,
    this.label,
    this.count,
    this.max = 99,
    this.icon,
    this.child,
    this.style,
    this.semanticLabel,
  }) : _variant = _Variant.accent,
       assert(label == null || count == null, 'Give label or count.');

  /// A danger badge, e.g. for unread counts or errors.
  const NeoBadge.danger({
    super.key,
    this.label,
    this.count,
    this.max = 99,
    this.icon,
    this.child,
    this.style,
    this.semanticLabel,
  }) : _variant = _Variant.danger,
       assert(label == null || count == null, 'Give label or count.');

  final _Variant _variant;

  /// Text of the badge.
  final String? label;

  /// A number to show instead of [label]. The badge is hidden when it is
  /// 0 or less.
  final int? count;

  /// Largest [count] shown as is; above it the badge shows "[max]+".
  final int max;

  /// Widget before the text, usually an `Icon`.
  final Widget? icon;

  /// Widget the badge sits on. The badge alone when null.
  final Widget? child;

  /// Overrides the theme's badge style.
  final NeoBadgeStyle? style;

  /// Label for screen readers, replacing the shown text, e.g. "3 unread".
  final String? semanticLabel;

  /// Whether the badge is shown: false for a [count] of 0 or less.
  bool get visible => count == null || count! > 0;

  String? get _text {
    if (label != null) return label;
    final count = this.count;
    if (count == null) return null;
    return count > max ? '$max+' : '$count';
  }

  @override
  Widget build(BuildContext context) {
    if (!visible) return this.child ?? const SizedBox.shrink();
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoBadgeStyle>([
      style,
      neo.badge,
      _defaults(neo, _variant),
    ]);
    final foreground = layers.value((s) => s.foregroundColor);
    final text = _text;
    final isDot = text == null && icon == null;

    Widget badge = NeoSurface(
      color: layers.value((s) => s.backgroundColor),
      foregroundColor: foreground,
      borderColor: layers.value((s) => s.borderColor),
      borderWidth: layers.value((s) => s.borderWidth),
      radius: layers.value((s) => s.radius),
      shadowOffset: Offset.zero,
      padding: isDot ? null : layers.value((s) => s.padding),
      child: isDot
          ? null
          : Align(
              widthFactor: 1,
              heightFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: layers.value((s) => s.iconSize),
                  color: foreground,
                ),
                child: DefaultTextStyle.merge(
                  style: layers
                      .value((s) => s.textStyle)
                      .copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  child: text == null
                      ? icon!
                      : NeoButtonLabel(
                          label: text,
                          uppercase: layers.value((s) => s.uppercase),
                          gap: layers.value((s) => s.gap),
                          icon: icon,
                        ),
                ),
              ),
            ),
    );
    if (isDot) {
      badge = SizedBox.square(
        dimension: layers.value((s) => s.dotSize),
        child: badge,
      );
    } else {
      final size = layers.value((s) => s.size);
      badge = ConstrainedBox(
        constraints: BoxConstraints(minWidth: size, minHeight: size),
        child: badge,
      );
    }
    if (semanticLabel != null) {
      badge = Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: badge,
      );
    }

    final child = this.child;
    if (child == null) return badge;
    final offset = layers.value((s) => s.offset);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The badge's centre goes on the child's top-end corner, moved by
    // offset toward the end and down.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: offset.dy,
          end: -offset.dx,
          child: FractionalTranslation(
            translation: Offset(rtl ? -0.5 : 0.5, -0.5),
            child: badge,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Variant>('variant', _variant))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 99))
      ..add(
        DiagnosticsProperty<NeoBadgeStyle>('style', style, defaultValue: null),
      );
  }
}

NeoBadgeStyle _defaults(NeoThemeData neo, _Variant variant) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final (background, foreground) = switch (variant) {
    _Variant.primary => (c.primary, c.onPrimary),
    _Variant.secondary => (c.surface, c.onSurface),
    _Variant.accent => (c.accent, c.onAccent),
    _Variant.danger => (c.danger, c.onDanger),
  };
  return NeoBadgeStyle(
    backgroundColor: background,
    foregroundColor: foreground,
    borderColor: c.border,
    borderWidth: m.borderWidthThin,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.xxs + 1),
    size: 22,
    dotSize: 12,
    iconSize: 14,
    gap: s.xxs,
    textStyle: neo.typography.label.copyWith(fontSize: 12, height: 1),
    uppercase: true,
    offset: const Offset(-2, 2),
  );
}

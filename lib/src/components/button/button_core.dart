import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_metrics.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/button/neo_button_style.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';

/// Size of a `NeoButton` or `NeoIconButton`. Heights never go below
/// `NeoMetrics.minTapTarget`.
enum NeoButtonSize {
  /// `minTapTarget` high (44 by default), small shadow.
  small,

  /// 52 high.
  medium,

  /// 64 high.
  large,
}

/// Built-in color presets, chosen by the named constructors.
enum NeoButtonVariant {
  /// Primary fill.
  primary,

  /// Surface fill.
  secondary,

  /// Accent fill.
  accent,

  /// Danger fill.
  danger,
}

/// Which family member is being built.
enum NeoButtonKind {
  /// `NeoButton`.
  button,

  /// `NeoIconButton`.
  icon,

  /// `NeoLinkButton`.
  link,
}

/// The style sources of one button, strongest first.
@immutable
class NeoButtonLayers {
  const NeoButtonLayers._(this._layers);

  /// Sources for a button or icon button of [variant], with [style] from
  /// the widget and [theme] from the context.
  factory NeoButtonLayers.of({
    required NeoThemeData neo,
    required NeoButtonThemeData theme,
    required NeoButtonKind kind,
    required NeoButtonVariant variant,
    required NeoButtonSize size,
    required NeoButtonStyle? style,
  }) {
    if (kind == NeoButtonKind.link) {
      return NeoButtonLayers._([style, theme.link, _linkDefaults(neo)]);
    }
    final themed = switch (variant) {
      NeoButtonVariant.primary => theme.primary,
      NeoButtonVariant.secondary => theme.secondary,
      NeoButtonVariant.accent => theme.accent,
      NeoButtonVariant.danger => theme.danger,
    };
    return NeoButtonLayers._([
      style,
      if (kind == NeoButtonKind.icon) theme.icon,
      themed,
      theme.style,
      _defaults(neo, kind, variant, size),
    ]);
  }

  final List<NeoButtonStyle?> _layers;

  /// The first non-null value of a plain property.
  T value<T extends Object>(T? Function(NeoButtonStyle style) get) {
    for (final layer in _layers) {
      if (layer == null) continue;
      final result = get(layer);
      if (result != null) return result;
    }
    throw StateError('Button defaults define every property.');
  }

  /// The first non-null value of a state property for [states]. Resolves
  /// per state, so a layer that returns null for a state falls through.
  T resolve<T extends Object>(
    WidgetStateProperty<T?>? Function(NeoButtonStyle style) get,
    Set<WidgetState> states,
  ) {
    for (final layer in _layers) {
      if (layer == null) continue;
      final result = get(layer)?.resolve(states);
      if (result != null) return result;
    }
    throw StateError('Button defaults define every state property.');
  }
}

NeoButtonStyle _defaults(
  NeoThemeData neo,
  NeoButtonKind kind,
  NeoButtonVariant variant,
  NeoButtonSize size,
) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final (background, foreground) = switch (variant) {
    NeoButtonVariant.primary => (c.primary, c.onPrimary),
    NeoButtonVariant.secondary => (c.surface, c.onSurface),
    NeoButtonVariant.accent => (c.accent, c.onAccent),
    NeoButtonVariant.danger => (c.danger, c.onDanger),
  };
  final (height, horizontal, fontSize, iconSize) = switch (size) {
    NeoButtonSize.small => (m.minTapTarget, s.sm, 14.0, 18.0),
    NeoButtonSize.medium => (52.0, s.md, 16.0, 20.0),
    NeoButtonSize.large => (64.0, s.lg, 20.0, 26.0),
  };
  final offset = size == NeoButtonSize.small
      ? m.shadowOffsetSmall
      : m.shadowOffset;
  // Hover lifts the button 2 px further from its shadow.
  final lifted = offset + Offset(offset.dx.sign * 2, offset.dy.sign * 2);

  return NeoButtonStyle(
    backgroundColor: _Enabled(background, c.disabled),
    foregroundColor: _Enabled(foreground, c.onDisabled),
    borderColor: _Enabled(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: WidgetStateProperty.fromMap({
      WidgetState.disabled: Offset.zero,
      // A press moves by the resting shadow, hovered or not.
      WidgetState.pressed: offset,
      WidgetState.hovered: lifted,
      WidgetState.any: offset,
    }),
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: kind == NeoButtonKind.icon
        ? EdgeInsets.zero
        : EdgeInsets.symmetric(horizontal: horizontal, vertical: s.xs),
    minimumSize: Size.square(height),
    iconSize: iconSize,
    gap: s.xs,
    textStyle: neo.typography.button.copyWith(fontSize: fontSize),
    uppercase: true,
  );
}

NeoButtonStyle _linkDefaults(NeoThemeData neo) {
  final c = neo.colors;
  return NeoButtonStyle(
    // Hover and press highlight the link like a marker.
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: const Color(0x00000000),
      WidgetState.hovered | WidgetState.pressed: c.accent,
      WidgetState.any: const Color(0x00000000),
    }),
    foregroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.hovered | WidgetState.pressed: c.onAccent,
      WidgetState.any: c.onBackground,
    }),
    borderColor: const WidgetStatePropertyAll(Color(0x00000000)),
    shadowColor: const WidgetStatePropertyAll(Color(0x00000000)),
    shadowOffset: const WidgetStatePropertyAll(Offset.zero),
    // The underline.
    borderWidth: neo.metrics.borderWidth,
    radius: 0,
    padding: EdgeInsets.symmetric(horizontal: neo.spacing.xxs),
    minimumSize: Size.square(neo.metrics.minTapTarget),
    iconSize: 18,
    gap: neo.spacing.xxs,
    textStyle: neo.typography.label,
    uppercase: true,
  );
}

/// [enabled] in every state but disabled.
class _Enabled implements WidgetStateProperty<Color> {
  const _Enabled(this.enabled, this.disabled);

  final Color enabled;
  final Color disabled;

  @override
  Color resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? disabled : enabled;
}

/// The label of a button: optional icons around text, as one paragraph so
/// it wraps and centers in any constraints, including unbounded ones.
class NeoButtonLabel extends StatelessWidget {
  /// Creates a label.
  const NeoButtonLabel({
    required this.label,
    required this.uppercase,
    required this.gap,
    super.key,
    this.icon,
    this.trailingIcon,
  });

  /// The text; screen readers get it as is.
  final String label;

  /// Whether to show [label] in upper case.
  final bool uppercase;

  /// Space between icons and text.
  final double gap;

  /// Widget before the text.
  final Widget? icon;

  /// Widget after the text.
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final text = uppercase ? label.toUpperCase() : label;
    if (icon == null && trailingIcon == null) {
      return Text(text, semanticsLabel: label, textAlign: TextAlign.center);
    }
    InlineSpan widget(Widget child) =>
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: child);
    return Text.rich(
      TextSpan(
        children: [
          if (icon != null) ...[widget(icon!), widget(SizedBox(width: gap))],
          // The screen reader label goes on the text, not on the whole
          // paragraph, so widgets inside (e.g. a chip's delete button)
          // keep their own semantics.
          TextSpan(text: text, semanticsLabel: label),
          if (trailingIcon != null) ...[
            widget(SizedBox(width: gap)),
            widget(trailingIcon!),
          ],
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// A `NeoInteraction` drawing a `NeoSurface` from resolved style layers.
/// Shared by `NeoButton` and `NeoIconButton`.
class NeoButtonCore extends StatelessWidget {
  /// Creates the core of a button.
  const NeoButtonCore({
    required this.layers,
    required this.onPressed,
    required this.child,
    super.key,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
    this.semanticLabel,
    this.excludeSemantics = false,
  });

  /// Style sources, strongest first.
  final NeoButtonLayers layers;

  /// See `NeoInteraction.onPressed`.
  final VoidCallback? onPressed;

  /// See `NeoInteraction.onLongPress`.
  final VoidCallback? onLongPress;

  /// Content inside the border.
  final Widget child;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  /// See `NeoInteraction.semanticLabel`.
  final String? semanticLabel;

  /// See `NeoInteraction.excludeSemantics`.
  final bool excludeSemantics;

  @override
  Widget build(BuildContext context) {
    final minTap = context.neo.metrics.minTapTarget;
    final minimum = layers.value((s) => s.minimumSize);
    // The room for the shadow comes from the resting offset, so the size
    // never changes with hover, press or disabling. The minimum size is
    // the box's; the tap target counts the whole surface.
    final shadowSpace = layers.resolve((s) => s.shadowOffset, const {});
    final space = NeoMetrics.insetsFor(shadowSpace);
    final constraints = BoxConstraints(
      minWidth: math.max(minimum.width + space.horizontal, minTap),
      minHeight: math.max(minimum.height + space.vertical, minTap),
    );
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final padding = layers.value((s) => s.padding);
    final iconSize = layers.value((s) => s.iconSize);
    final textStyle = layers.value((s) => s.textStyle);

    return NeoInteraction(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      semanticLabel: semanticLabel,
      excludeSemantics: excludeSemantics,
      builder: (context, states) {
        final foreground = layers.resolve((s) => s.foregroundColor, states);
        return ConstrainedBox(
          constraints: constraints,
          child: NeoSurface(
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            color: layers.resolve((s) => s.backgroundColor, states),
            foregroundColor: foreground,
            borderColor: layers.resolve((s) => s.borderColor, states),
            shadowColor: layers.resolve((s) => s.shadowColor, states),
            shadowOffset: layers.resolve((s) => s.shadowOffset, states),
            shadowSpace: shadowSpace,
            borderWidth: borderWidth,
            radius: radius,
            padding: padding,
            // Factors of 1 size to the content but honor the minimum size,
            // centering the content in it.
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(size: iconSize, color: foreground),
                child: DefaultTextStyle.merge(
                  style: textStyle.copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

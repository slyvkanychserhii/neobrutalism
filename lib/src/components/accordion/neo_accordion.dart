import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/accordion/neo_accordion_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A bordered section whose header opens and closes its [child].
///
/// A tap, Enter or Space on the header toggles it; open, the header turns
/// to the accent and its chevron turns over, and the content slides out
/// under a line. Screen readers hear whether it is expanded. It starts
/// open with [initiallyExpanded] and reports each change to
/// [onExpansionChanged]; it cannot be toggled when [enabled] is false.
///
/// The look comes from [style], then `NeoThemeData.accordion`, then
/// defaults derived from the theme.
class NeoAccordion extends StatefulWidget {
  /// Creates an accordion.
  const NeoAccordion({
    required this.title,
    required this.child,
    super.key,
    this.subtitle,
    this.leading,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.style,
  });

  /// The header's text.
  final String title;

  /// Smaller text under the title.
  final String? subtitle;

  /// A widget before the title, usually an icon.
  final Widget? leading;

  /// The content shown while open.
  final Widget child;

  /// Whether it starts open.
  final bool initiallyExpanded;

  /// Called with the new state each time it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether the header can be toggled.
  final bool enabled;

  /// Overrides the theme's accordion style.
  final NeoAccordionStyle? style;

  @override
  State<NeoAccordion> createState() => _NeoAccordionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initially expanded',
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _NeoAccordionState extends State<NeoAccordion> {
  late bool _open = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _open = !_open);
    widget.onExpansionChanged?.call(_open);
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoAccordionStyle>([
      widget.style,
      neo.accordion,
      _defaults(neo),
    ]);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = still ? Duration.zero : neo.motion.standard;
    final curve = neo.motion.curve;
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final gap = layers.value((s) => s.gap);
    final subtitle = widget.subtitle;
    final leading = widget.leading;

    final header = NeoInteraction(
      onPressed: widget.enabled ? _toggle : null,
      expanded: _open,
      semanticLabel: subtitle == null
          ? widget.title
          : '${widget.title}\n$subtitle',
      excludeSemantics: true,
      builder: (context, interaction) {
        final states = {...interaction, if (_open) WidgetState.selected};
        final foreground = layers.resolve(
          (s) => s.headerForegroundColor,
          states,
        );
        final title = widget.title;
        final ring = neo.metrics.focusRingWidth;
        final ringGap = neo.metrics.focusRingGap;
        return ColoredBox(
          color: layers.resolve((s) => s.headerColor, states),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: layers.value((s) => s.headerMinHeight),
                ),
                child: Padding(
                  padding: layers.value((s) => s.headerPadding),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(color: foreground),
                          child: leading,
                        ),
                        SizedBox(width: gap),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              layers.value((s) => s.uppercase)
                                  ? title.toUpperCase()
                                  : title,
                              style: layers
                                  .value((s) => s.titleStyle)
                                  .copyWith(color: foreground),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle,
                                style: layers
                                    .value((s) => s.subtitleStyle)
                                    .copyWith(
                                      color: layers.resolve(
                                        (s) => s.subtitleColor,
                                        states,
                                      ),
                                    ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: gap),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: duration,
                        curve: curve,
                        child: Icon(
                          NeoIcons.expandMore,
                          size: layers.value((s) => s.iconSize),
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Inside the header: outside, it would lie on the border.
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(ringGap),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: layers.resolve((s) => s.focusColor, states),
                          width: ring,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    final content = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: layers.value((s) => s.borderColor),
            width: borderWidth,
          ),
        ),
      ),
      child: Padding(
        padding: layers
            .value((s) => s.contentPadding)
            .add(EdgeInsets.only(top: borderWidth)),
        child: DefaultTextStyle.merge(
          style: layers
              .value((s) => s.contentTextStyle)
              .copyWith(color: neo.colors.onSurface),
          child: widget.child,
        ),
      ),
    );

    return NeoSurface(
      color: layers.value((s) => s.backgroundColor),
      borderColor: layers.value((s) => s.borderColor),
      shadowColor: layers.value((s) => s.shadowColor),
      shadowOffset: layers.value((s) => s.shadowOffset),
      borderWidth: borderWidth,
      radius: radius,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(math.max(0, radius - borderWidth)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            header,
            // AnimatedSize does not take a zero duration: with animations
            // off the content shows and hides at once.
            if (still)
              if (_open) content else const SizedBox.shrink()
            else
              AnimatedSize(
                duration: duration,
                curve: curve,
                alignment: Alignment.topCenter,
                child: _open ? content : const SizedBox(width: double.infinity),
              ),
          ],
        ),
      ),
    );
  }
}

NeoAccordionStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoAccordionStyle(
    // Open: the header takes the accent.
    headerColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.accent,
      WidgetState.any: c.surface,
    }),
    headerForegroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.onSurface,
    }),
    subtitleColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.onSurfaceMuted,
    }),
    // On the open header the ring takes its text color: the focus color
    // can be the accent itself (lime, in the dark theme).
    focusColor: WidgetStateProperty.fromMap({
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.focus,
    }),
    backgroundColor: c.surface,
    borderColor: c.border,
    shadowColor: c.shadow,
    shadowOffset: Offset.zero,
    borderWidth: m.borderWidth,
    radius: m.radius,
    headerPadding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.sm),
    headerMinHeight: 56,
    contentPadding: EdgeInsets.all(s.md),
    gap: s.sm,
    iconSize: 28,
    titleStyle: neo.typography.title.copyWith(fontSize: 17),
    subtitleStyle: neo.typography.caption,
    contentTextStyle: neo.typography.body,
    uppercase: true,
  );
}

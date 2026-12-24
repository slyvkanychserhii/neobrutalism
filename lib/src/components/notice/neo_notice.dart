import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_colors.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/notice/neo_notice_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// What a [NeoNotice] tells: it picks the icon and its block's colors.
enum NeoNoticeKind {
  /// News or a fact: the primary color, an i.
  info,

  /// A hint: the accent, a light bulb.
  tip,

  /// Something went well: the success color, a check.
  success,

  /// Something to mind: the warning color, a triangle.
  warning,

  /// Something went wrong: the danger color, an exclamation mark.
  danger,
}

/// A notice in the page's flow, as neo_ui's: a bordered box with a colored
/// block for the icon at the start, then the title in capitals, the
/// message and an optional [action].
///
/// The icon says what kind of notice it is along with the color, so that
/// it does not rest on color alone; the texts are always in the surface's
/// ink, for contrast. With [onClose] a close button shows at the end,
/// read as [closeLabel].
class NeoNotice extends StatelessWidget {
  /// Creates a notice.
  const NeoNotice({
    required this.message,
    super.key,
    this.title,
    this.kind = NeoNoticeKind.info,
    this.icon,
    this.color,
    this.foregroundColor,
    this.action,
    this.onClose,
    this.closeLabel = 'Close',
    this.style,
  });

  /// The text under the title.
  final String message;

  /// The title, shown in capitals.
  final String? title;

  /// What the notice tells; it picks the icon and its block's colors.
  final NeoNoticeKind kind;

  /// The icon in place of the kind's.
  final IconData? icon;

  /// The icon block's fill in place of the kind's.
  final Color? color;

  /// The icon's color in place of the kind's.
  final Color? foregroundColor;

  /// A widget under the message, usually a link button.
  final Widget? action;

  /// Shows a close button, called when it is pressed.
  final VoidCallback? onClose;

  /// The close button's name for screen readers.
  final String closeLabel;

  /// Overrides the theme's notice style.
  final NeoNoticeStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoNoticeStyle>([
      style,
      neo.notice,
      neoNoticeDefaults(neo),
    ]);
    final (fill, ink, glyph) = neoNoticeKindLook(neo.colors, kind);
    final padding = layers.value((s) => s.padding);
    final gap = layers.value((s) => s.gap);
    final borderWidth = layers.value((s) => s.borderWidth);
    final title = this.title;
    final action = this.action;
    final onClose = this.onClose;

    return Semantics(
      container: true,
      child: NeoSurface(
        color: layers.value((s) => s.backgroundColor),
        borderColor: layers.value((s) => s.borderColor),
        borderWidth: borderWidth,
        shadowColor: layers.value((s) => s.shadowColor),
        shadowOffset: layers.value((s) => s.shadowOffset),
        radius: layers.value((s) => s.radius),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: layers.value((s) => s.iconWidth),
                decoration: BoxDecoration(
                  color: color ?? fill,
                  border: BorderDirectional(
                    end: BorderSide(
                      color: layers.value((s) => s.borderColor),
                      width: borderWidth,
                    ),
                  ),
                ),
                alignment: Alignment.topCenter,
                padding: EdgeInsets.only(top: padding.vertical / 2),
                child: ExcludeSemantics(
                  child: Icon(
                    icon ?? glyph,
                    size: layers.value((s) => s.iconSize),
                    color: foregroundColor ?? ink,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null) ...[
                        Text(
                          title.toUpperCase(),
                          style: layers
                              .value((s) => s.titleStyle)
                              .copyWith(
                                color: layers.value((s) => s.titleColor),
                              ),
                        ),
                        SizedBox(height: gap),
                      ],
                      Text(
                        message,
                        style: layers
                            .value((s) => s.textStyle)
                            .copyWith(color: layers.value((s) => s.textColor)),
                      ),
                      if (action != null) ...[
                        SizedBox(height: gap * 2),
                        action,
                      ],
                    ],
                  ),
                ),
              ),
              if (onClose != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: _CloseButton(
                    onPressed: onClose,
                    label: closeLabel,
                    style: layers,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('message', message))
      ..add(EnumProperty<NeoNoticeKind>('kind', kind))
      ..add(
        FlagProperty('closable', value: onClose != null, ifTrue: 'closable'),
      );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({
    required this.onPressed,
    required this.label,
    required this.style,
  });

  final VoidCallback onPressed;
  final String label;
  final NeoStyleLayers<NeoNoticeStyle> style;

  @override
  Widget build(BuildContext context) {
    final metrics = context.neo.metrics;
    final size = metrics.minTapTarget;
    return NeoInteraction(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) => SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Icon(
              NeoIcons.close,
              color: style.resolve((s) => s.closeColor, states),
            ),
            if (states.contains(WidgetState.focused))
              Padding(
                padding: EdgeInsets.all(metrics.focusRingGap),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: style.value((s) => s.focusColor),
                      width: metrics.focusRingWidth,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The fill, ink and icon of [kind]'s icon block in [colors].
@visibleForTesting
(Color, Color, IconData) neoNoticeKindLook(
  NeoColors colors,
  NeoNoticeKind kind,
) => switch (kind) {
  NeoNoticeKind.info => (colors.primary, colors.onPrimary, NeoIcons.info),
  NeoNoticeKind.tip => (
    colors.accent,
    colors.onAccent,
    NeoIcons.lightbulbOutline,
  ),
  NeoNoticeKind.success => (
    colors.success,
    colors.onSuccess,
    NeoIcons.checkCircleOutline,
  ),
  NeoNoticeKind.warning => (
    colors.warning,
    colors.onWarning,
    NeoIcons.warningAmber,
  ),
  NeoNoticeKind.danger => (
    colors.danger,
    colors.onDanger,
    NeoIcons.errorOutline,
  ),
};

/// The built-in notice style for [neo]: neo_ui's, a bordered box with no
/// shadow and an icon block 48 wide.
@visibleForTesting
NeoNoticeStyle neoNoticeDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final t = neo.typography;
  return NeoNoticeStyle(
    backgroundColor: c.surface,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    shadowColor: c.shadow,
    shadowOffset: Offset.zero,
    radius: m.radius,
    iconWidth: 48,
    iconSize: 24,
    titleColor: c.onSurface,
    titleStyle: t.label,
    textColor: c.onSurface,
    textStyle: t.body.copyWith(fontSize: 14),
    padding: EdgeInsets.all(s.sm),
    gap: s.xxs,
    closeColor: WidgetStateProperty.fromMap({
      WidgetState.hovered | WidgetState.pressed: c.primary,
      WidgetState.any: c.onSurface,
    }),
    focusColor: c.focus,
  );
}

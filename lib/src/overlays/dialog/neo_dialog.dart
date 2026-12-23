import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/dialog/neo_dialog_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A dialog: an optional [icon], a [title], [content] and [actions], in a
/// bordered box with a hard shadow, centered on the screen.
///
/// Show it with [showNeoDialog], which lays the theme's scrim over the
/// page, keeps the focus inside, and closes on Escape or a tap on the
/// scrim when dismissible. The dialog does not close itself: its actions
/// call `Navigator.pop`, with a result if they like.
///
/// The [content] scrolls when the dialog would not fit the screen. Its
/// look comes from [style], then `NeoThemeData.dialog`, then defaults
/// derived from the theme.
class NeoDialog extends StatelessWidget {
  /// Creates a dialog.
  const NeoDialog({
    super.key,
    this.icon,
    this.title,
    this.content,
    this.actions = const [],
    this.semanticLabel,
    this.style,
  });

  /// Widget above the title, usually an `Icon`.
  final Widget? icon;

  /// The title, usually a `Text`.
  final Widget? title;

  /// The body, usually a `Text`; it scrolls when long.
  final Widget? content;

  /// Buttons at the bottom, from the start to the end; they wrap onto more
  /// lines when they do not fit.
  final List<Widget> actions;

  /// Name of the dialog for screen readers, announced when it opens.
  final String? semanticLabel;

  /// Overrides the theme's dialog style.
  final NeoDialogStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoDialogStyle>([
      style,
      neo.dialog,
      neoDialogDefaults(neo),
    ]);
    final foreground = layers.value((s) => s.foregroundColor);
    final gap = layers.value((s) => s.gap);
    final media = MediaQuery.of(context);
    final textStyle = layers
        .value((s) => s.textStyle)
        .copyWith(color: foreground);

    final children = <Widget>[
      if (icon case final icon?)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconTheme.merge(
            data: IconThemeData(
              color: foreground,
              size: layers.value((s) => s.iconSize),
            ),
            child: icon,
          ),
        ),
      if (title case final title?)
        DefaultTextStyle(
          style: layers.value((s) => s.titleStyle).copyWith(color: foreground),
          child: Semantics(header: true, child: title),
        ),
      if (content case final content?)
        Flexible(
          child: SingleChildScrollView(
            child: DefaultTextStyle(style: textStyle, child: content),
          ),
        ),
      if (actions.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: gap / 2),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: gap,
            runSpacing: gap,
            children: actions,
          ),
        ),
    ];

    return Padding(
      padding:
          layers.value((s) => s.margin).resolve(Directionality.of(context)) +
          media.padding +
          media.viewInsets,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: layers.value((s) => s.maxWidth),
          ),
          child: Semantics(
            scopesRoute: true,
            namesRoute: semanticLabel != null,
            explicitChildNodes: true,
            label: semanticLabel,
            child: NeoSurface(
              color: layers.value((s) => s.backgroundColor),
              foregroundColor: foreground,
              borderColor: layers.value((s) => s.borderColor),
              shadowColor: layers.value((s) => s.shadowColor),
              shadowOffset: layers.value((s) => s.shadowOffset),
              borderWidth: layers.value((s) => s.borderWidth),
              radius: layers.value((s) => s.radius),
              padding: layers.value((s) => s.padding),
              child: DefaultTextStyle(
                style: textStyle,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) SizedBox(height: gap),
                      children[i],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeoDialogStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [builder]'s widget, usually a [NeoDialog], as a modal route over
/// the page, and returns the value it is popped with.
///
/// The page is covered by [barrierColor], else the theme's dialog barrier
/// (`NeoColors.scrim` by default). With [barrierDismissible], a tap on it
/// or Escape closes the dialog, with a null result; [barrierLabel] names
/// it for screen readers. The focus stays in the dialog while it is open
/// and goes back where it was when it closes. The dialog fades and grows
/// in, unless the platform asks to reduce motion.
Future<T?> showNeoDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final neo = context.neo;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final motion = neo.motion;
  return navigator.push(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor:
          barrierColor ??
          NeoStyleLayers<NeoDialogStyle>([
            neo.dialog,
            neoDialogDefaults(neo),
          ]).value((s) => s.barrierColor),
      transitionDuration: still ? Duration.zero : motion.standard,
      settings: routeSettings,
      pageBuilder: (context, _, _) => themes.wrap(Builder(builder: builder)),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: motion.emphasizedCurve,
          reverseCurve: motion.curve,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// The built-in dialog style for [neo]: a surface with the large shadow
/// over the scrim.
@visibleForTesting
NeoDialogStyle neoDialogDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoDialogStyle(
    backgroundColor: c.surface,
    foregroundColor: c.onSurface,
    borderColor: c.border,
    shadowColor: c.shadow,
    barrierColor: c.scrim,
    shadowOffset: m.shadowOffset,
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.all(s.lg),
    margin: EdgeInsets.all(s.lg),
    maxWidth: 560,
    gap: s.md,
    iconSize: 32,
    titleStyle: neo.typography.title,
    textStyle: neo.typography.body,
  );
}

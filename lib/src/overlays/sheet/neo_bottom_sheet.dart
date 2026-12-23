import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/sheet/neo_sheet_style.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A panel at the bottom of the screen: a flat box from side to side with
/// a border along its top, a drag handle and [child] below it. Its
/// content keeps clear of the system's bottom padding, which the panel
/// covers.
///
/// Show it with [showNeoBottomSheet], which slides it up over the theme's
/// scrim, keeps the focus inside, and closes it on Escape, a tap on the
/// scrim or a drag down. It grows to fit [child], up to nine tenths of the
/// screen; give it a scrollable child for long content.
///
/// Its look comes from [style], then `NeoThemeData.sheet`, then defaults
/// derived from the theme.
class NeoBottomSheet extends StatelessWidget {
  /// Creates a bottom sheet.
  const NeoBottomSheet({
    required this.child,
    super.key,
    this.showHandle = true,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// Whether to show the drag handle on top.
  final bool showHandle;

  /// Name of the sheet for screen readers, announced when it opens.
  final String? semanticLabel;

  /// Overrides the theme's sheet style.
  final NeoSheetStyle? style;

  /// Most of the screen's height a sheet takes.
  static const double maxHeightFactor = 0.9;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoSheetStyle>([
      style,
      neo.sheet,
      neoSheetDefaults(neo),
    ]);
    final foreground = layers.value((s) => s.foregroundColor);
    final padding = layers.value((s) => s.padding);
    return Semantics(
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
        // Clear of the system's bottom padding the sheet covers.
        padding: padding.add(
          EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        ),
        child: DefaultTextStyle(
          style: layers.value((s) => s.textStyle).copyWith(color: foreground),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHandle)
                Padding(
                  padding: EdgeInsets.only(bottom: neo.spacing.sm),
                  child: Center(
                    child: SizedBox(
                      width: 40,
                      height: 4,
                      child: ColoredBox(
                        color: layers.value((s) => s.handleColor),
                      ),
                    ),
                  ),
                ),
              Flexible(child: child),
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
      ..add(FlagProperty('showHandle', value: showHandle, ifFalse: 'no handle'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeoSheetStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows [builder]'s widget, usually a [NeoBottomSheet], sliding up from
/// the bottom of the screen over the page, and returns the value it is
/// popped with.
///
/// The page is covered by [barrierColor], else the theme's sheet barrier
/// (`NeoColors.scrim` by default). With [isDismissible], a tap on it or
/// Escape closes the sheet, with a null result; [barrierLabel] names it
/// for screen readers. With [enableDrag], dragging the sheet down closes
/// it, when it goes past half its height or is flung. The sheet sits on
/// the screen's bottom edge, or on the keyboard; where it touches an edge
/// its border lies past it. The focus stays in it while it is open.
Future<T?> showNeoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  String barrierLabel = 'Dismiss',
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final neo = context.neo;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final layers = NeoStyleLayers<NeoSheetStyle>([
    neo.sheet,
    neoSheetDefaults(neo),
  ]);
  final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return navigator.push(
    _NeoSheetRoute<T>(
      builder: builder,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      dismissible: isDismissible,
      enableDrag: enableDrag,
      label: barrierLabel,
      color: barrierColor ?? layers.value((s) => s.barrierColor),
      margin: layers.value((s) => s.margin),
      maxWidth: layers.value((s) => s.maxWidth),
      bleed: layers.value((s) => s.borderWidth),
      duration: still ? Duration.zero : neo.motion.slow,
      curve: neo.motion.emphasizedCurve,
      settings: routeSettings,
    ),
  );
}

class _NeoSheetRoute<T> extends PopupRoute<T> {
  _NeoSheetRoute({
    required this.builder,
    required this.themes,
    required this.dismissible,
    required this.enableDrag,
    required this.label,
    required this.color,
    required this.margin,
    required this.maxWidth,
    required this.bleed,
    required this.duration,
    required this.curve,
    super.settings,
  });

  final WidgetBuilder builder;
  final CapturedThemes themes;
  final bool dismissible;
  final bool enableDrag;
  final String label;
  final Color color;
  final EdgeInsetsGeometry margin;
  final double maxWidth;
  final double bleed;
  final Duration duration;
  final Curve curve;

  // While and after a drag the sheet follows the finger: no curve.
  bool _dragged = false;

  @override
  bool get barrierDismissible => dismissible;

  @override
  String get barrierLabel => label;

  @override
  Color get barrierColor => color;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(_SheetFrame<T>(route: this));

  void _drag(double delta, double height) {
    if (!enableDrag || height <= 0) return;
    _dragged = true;
    controller!.value -= delta / height;
  }

  void _release(double velocity, NavigatorState navigator) {
    if (!enableDrag || !_dragged) return;
    final controller = this.controller!;
    // Flung down, or let go below half its height: it closes.
    if (velocity > 700 || (velocity > -700 && controller.value < 0.5)) {
      if (isCurrent) navigator.pop();
    } else {
      controller.animateTo(1, duration: duration, curve: curve);
    }
  }
}

class _SheetFrame<T> extends StatefulWidget {
  const _SheetFrame({required this.route});

  final _NeoSheetRoute<T> route;

  @override
  State<_SheetFrame<T>> createState() => _SheetFrameState<T>();
}

class _SheetFrameState<T> extends State<_SheetFrame<T>> {
  final GlobalKey _sheetKey = GlobalKey();

  double get _height {
    final box = _sheetKey.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.height : 0;
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final media = MediaQuery.of(context);
    final margin = route.margin.resolve(Directionality.of(context));
    final keyboard = media.viewInsets.bottom;
    final bottom = keyboard + margin.bottom;
    final left = margin.left + media.padding.left;
    final right = margin.right + media.padding.right;
    // On an edge of the screen (or on the keyboard) the sheet's border
    // there is pushed past it, so the sheet reads as part of the edge.
    final wide = media.size.width - left - right <= route.maxWidth;
    final bleed = EdgeInsets.fromLTRB(
      wide && left == 0 ? route.bleed : 0,
      0,
      wide && right == 0 ? route.bleed : 0,
      margin.bottom == 0 ? route.bleed : 0,
    );
    // The part of the system's bottom padding the sheet covers: its
    // content keeps out of it.
    final covered = math.max(0, media.padding.bottom - bottom).toDouble();
    Widget sheet = KeyedSubtree(
      key: _sheetKey,
      child: MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(bottom: covered),
          viewPadding: media.viewPadding.copyWith(bottom: covered),
          viewInsets: media.viewInsets.copyWith(bottom: 0),
        ),
        child: Builder(builder: route.builder),
      ),
    );
    if (route.enableDrag) {
      sheet = GestureDetector(
        excludeFromSemantics: true,
        // It travels its height and the space below it.
        onVerticalDragUpdate: (d) =>
            route._drag(d.primaryDelta ?? 0, _height + bottom),
        onVerticalDragEnd: (d) =>
            route._release(d.primaryVelocity ?? 0, Navigator.of(context)),
        child: sheet,
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(left, media.padding.top, right, bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: route.maxWidth,
            maxHeight:
                (media.size.height - media.padding.top - bottom) *
                NeoBottomSheet.maxHeightFactor,
          ),
          child: AnimatedBuilder(
            animation: route.animation!,
            builder: (context, child) {
              final t = route.animation!.value;
              final shown = route._dragged ? t : route.curve.transform(t);
              // Out by its own height and the space below it.
              return Transform.translate(
                offset: Offset(0, (1 - shown) * bottom),
                child: FractionalTranslation(
                  translation: Offset(0, 1 - shown),
                  child: child,
                ),
              );
            },
            child: _Bleed(bleed: bleed, child: sheet),
          ),
        ),
      ),
    );
  }
}

/// Lays its child out larger by [bleed] and lets it reach past its own
/// box by that much on each side: past the edge of the screen there.
class _Bleed extends SingleChildRenderObjectWidget {
  const _Bleed({required this.bleed, super.child});

  final EdgeInsets bleed;

  @override
  _RenderBleed createRenderObject(BuildContext context) => _RenderBleed(bleed);

  @override
  void updateRenderObject(BuildContext context, _RenderBleed renderObject) {
    renderObject.bleed = bleed;
  }
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this._bleed) : super(null);

  EdgeInsets get bleed => _bleed;
  EdgeInsets _bleed;
  set bleed(EdgeInsets value) {
    if (value == _bleed) return;
    _bleed = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.loosen().copyWith(
        maxWidth: constraints.maxWidth + bleed.horizontal,
        maxHeight: constraints.maxHeight + bleed.vertical,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(
        child.size.width - bleed.horizontal,
        child.size.height - bleed.vertical,
      ),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      -bleed.left,
      -bleed.top,
    );
  }
}

/// The built-in sheet style for [neo]: a flat panel on the screen's
/// bottom edge, from side to side, with a border along its top.
@visibleForTesting
NeoSheetStyle neoSheetDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoSheetStyle(
    backgroundColor: c.surface,
    foregroundColor: c.onSurface,
    borderColor: c.border,
    shadowColor: c.shadow,
    barrierColor: c.scrim,
    handleColor: c.border,
    shadowOffset: Offset.zero,
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.fromLTRB(s.lg, s.sm, s.lg, s.lg),
    margin: EdgeInsets.zero,
    maxWidth: 640,
    textStyle: neo.typography.body,
  );
}

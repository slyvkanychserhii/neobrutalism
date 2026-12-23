import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Wraps [child] in what an app provides: direction, media query, default
/// shortcuts (Enter and Space activate) and a theme.
Widget testApp(
  Widget child, {
  NeoThemeData? theme,
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: NeoTheme(
          data: theme ?? NeoThemeData.light(),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

/// A real app around [child], for widgets that need one: an overlay (text
/// selection handles, menus) and localizations. [child] can change between
/// pumps; the overlay keeps one entry and rebuilds it.
Widget overlayApp(
  Widget child, {
  NeoThemeData? theme,
  AlignmentGeometry alignment = Alignment.center,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  debugShowCheckedModeBanner: false,
  builder: (context, _) => NeoTheme(
    data: theme ?? NeoThemeData.light(),
    child: _OverlayHost(
      child: Align(alignment: alignment, child: child),
    ),
  ),
);

class _OverlayHost extends StatefulWidget {
  const _OverlayHost({required this.child});

  final Widget child;

  @override
  State<_OverlayHost> createState() => _OverlayHostState();
}

class _OverlayHostState extends State<_OverlayHost> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (context) => widget.child,
  );

  @override
  void didUpdateWidget(_OverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}

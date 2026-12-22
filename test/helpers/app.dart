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

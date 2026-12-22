import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/pages/foundation_page.dart';

void main() => runApp(const GalleryApp());

/// Component gallery. Deliberately a plain [WidgetsApp]: the package must
/// not need Material or Cupertino.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  static final _light = NeoThemeData.light();
  static final _dark = NeoThemeData.dark();

  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    final theme = _isDark ? _dark : _light;
    return AnimatedNeoTheme(
      data: theme,
      child: WidgetsApp(
        title: 'neobrutalism',
        color: theme.colors.primary,
        debugShowCheckedModeBanner: false,
        builder: (context, _) => FoundationPage(
          dark: _isDark,
          onToggleDark: () => setState(() => _isDark = !_isDark),
        ),
      ),
    );
  }
}

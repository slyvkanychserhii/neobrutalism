import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/pages/foundation_page.dart';
import 'package:neobrutalism_example/pages/primitives_page.dart';
import 'package:neobrutalism_example/widgets/demo_button.dart';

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
        builder: (context, _) => GalleryShell(
          isDark: _isDark,
          onToggleDark: () => setState(() => _isDark = !_isDark),
        ),
      ),
    );
  }
}

/// Page switcher and theme toggle around the gallery pages.
class GalleryShell extends StatefulWidget {
  const GalleryShell({
    required this.isDark,
    required this.onToggleDark,
    super.key,
  });

  final bool isDark;
  final VoidCallback onToggleDark;

  @override
  State<GalleryShell> createState() => _GalleryShellState();
}

class _GalleryShellState extends State<GalleryShell> {
  static const _pages = <(String, Widget)>[
    ('Foundation', FoundationPage()),
    ('Primitives', PrimitivesPage()),
  ];

  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    final s = neo.spacing;
    return ColoredBox(
      color: c.background,
      child: DefaultTextStyle(
        style: neo.typography.body.copyWith(color: c.onBackground),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(s.screen),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('NEOBRUTALISM', style: neo.typography.display),
                  ),
                  DemoButton(
                    label: widget.isDark ? 'Light' : 'Dark',
                    color: c.accent,
                    foregroundColor: c.onAccent,
                    onPressed: widget.onToggleDark,
                  ),
                ],
              ),
              SizedBox(height: s.lg),
              Wrap(
                spacing: s.md,
                runSpacing: s.md,
                children: [
                  for (final (i, (name, _)) in _pages.indexed)
                    DemoButton(
                      label: name,
                      selected: i == _page,
                      onPressed: () => setState(() => _page = i),
                    ),
                ],
              ),
              SizedBox(height: s.xl),
              _pages[_page].$2,
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/pages/buttons_page.dart';
import 'package:neobrutalism_example/pages/content_page.dart';
import 'package:neobrutalism_example/pages/fields_page.dart';
import 'package:neobrutalism_example/pages/foundation_page.dart';
import 'package:neobrutalism_example/pages/primitives_page.dart';
import 'package:neobrutalism_example/pages/toggles_page.dart';

void main() => runApp(const GalleryApp());

/// Component gallery. Deliberately a plain [WidgetsApp]: the package must
/// not need Material or Cupertino.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late final OverlayEntry _page = OverlayEntry(
    builder: (context) => GalleryShell(
      isDark: _isDark,
      onToggleDark: () {
        setState(() => _isDark = !_isDark);
        _page.markNeedsBuild();
      },
    ),
  );

  @override
  void dispose() {
    _page
      ..remove()
      ..dispose();
    super.dispose();
  }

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
        // No navigator here, so an overlay of our own: text fields float
        // their selection handles and menu in it.
        builder: (context, _) => Overlay(initialEntries: [_page]),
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
    ('Buttons', ButtonsPage()),
    ('Content', ContentPage()),
    ('Toggles', TogglesPage()),
    ('Fields', FieldsPage()),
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
        // Above the keyboard, as a Scaffold does: the list shrinks, so
        // every field can scroll into view while it is up.
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.all(s.screen),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'NEOBRUTALISM',
                        style: neo.typography.display,
                      ),
                    ),
                    NeoButton.accent(
                      label: widget.isDark ? 'Light' : 'Dark',
                      onPressed: widget.onToggleDark,
                    ),
                  ],
                ),
                SizedBox(height: s.lg),
                Wrap(
                  spacing: s.sm,
                  runSpacing: s.sm,
                  children: [
                    for (final (i, (name, _)) in _pages.indexed)
                      if (i == _page)
                        NeoButton(label: name, onPressed: () {})
                      else
                        NeoButton.secondary(
                          label: name,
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
      ),
    );
  }
}

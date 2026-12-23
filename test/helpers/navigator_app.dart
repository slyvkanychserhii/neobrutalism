import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// A real app with a navigator around [home], for routes (dialogs,
/// sheets). The theme is inside the route, as an app's page may have its
/// own: shown routes must carry it over.
Widget navigatorApp(Widget home, {NeoThemeData? theme}) => WidgetsApp(
  color: const Color(0xFF000000),
  debugShowCheckedModeBanner: false,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: NeoTheme(
    data: theme ?? NeoThemeData.light(),
    child: Builder(
      builder: (context) => ColoredBox(
        color: context.neo.colors.background,
        child: SizedBox.expand(child: home),
      ),
    ),
  ),
);

/// A button that calls [onPressed] with its context, to show a route.
class Opener extends StatelessWidget {
  /// Creates an opener labelled [label].
  const Opener(this.label, this.onPressed, {super.key});

  /// The button's label.
  final String label;

  /// Called with the button's context.
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: NeoButton(label: label, onPressed: () => onPressed(context)),
  );
}

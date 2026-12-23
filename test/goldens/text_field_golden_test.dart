@Tags(['golden'])
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

/// Text fields in their states.
class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    TextEditingController text(String value) =>
        TextEditingController(text: value);
    Widget cell(Widget child) => SizedBox(width: 260, child: child);
    const searchIcon = SizedBox.square(
      dimension: 20,
      child: Icon(NeoIcons.search),
    );

    return ColoredBox(
      color: neo.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 24,
          runSpacing: 20,
          children: [
            cell(const NeoTextField(label: 'Empty', hint: 'A hint')),
            cell(
              NeoTextField(
                label: 'Filled',
                controller: text('Some text'),
                helper: 'Helper text',
              ),
            ),
            cell(
              NeoTextField(
                label: 'Focused',
                autofocus: true,
                controller: text('Typing'),
                clearLabel: 'Clear',
              ),
            ),
            cell(
              NeoTextField(
                label: 'Error',
                controller: text('not-an-email'),
                error: 'Not an email',
              ),
            ),
            cell(
              NeoTextField(
                label: 'Disabled',
                enabled: false,
                controller: text('Cannot change'),
              ),
            ),
            cell(
              NeoTextField(
                label: 'Counter',
                controller: text('Short'),
                maxLength: 20,
                helper: 'At most 20',
              ),
            ),
            cell(
              const NeoTextField(
                hint: 'Prefix and suffix',
                prefix: searchIcon,
                suffix: Icon(NeoIcons.close),
              ),
            ),
            cell(
              NeoTextField(
                label: 'Password',
                obscureText: true,
                revealLabel: 'Show password',
                controller: text('secret'),
              ),
            ),
            cell(
              NeoTextField(
                label: 'Multiline',
                maxLines: null,
                minLines: 3,
                controller: text(
                  'Several lines of text that wrap inside the box.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _app(Widget child, NeoThemeData theme) =>
    overlayApp(child, theme: theme, alignment: Alignment.topLeft);

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('text fields $name', (tester) async {
      tester.view
        ..physicalSize = const Size(868, 408)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const _Sheet(), theme));
      await tester.pump();
      // The cursor blinks: hide it, so the image does not depend on time.
      for (final state in tester.stateList<EditableTextState>(
        find.byType(EditableText),
      )) {
        state.renderEditable.showCursor.value = false;
      }
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/text_fields_$name.png'),
      );
    });

    testWidgets('text field menu $name', (tester) async {
      tester.view
        ..physicalSize = const Size(420, 220)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: 'hello world');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 90, 20, 20),
            child: SizedBox(
              width: 300,
              child: NeoTextField(controller: controller),
            ),
          ),
          theme,
        ),
      );
      await tester.longPressAt(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(12, 10),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/text_field_menu_$name.png'),
      );
    });

    testWidgets('text field cursor handle $name', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view
        ..physicalSize = const Size(420, 120)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: 'hello world');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: 300,
              child: NeoTextField(controller: controller),
            ),
          ),
          theme,
        ),
      );
      await tester.tapAt(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(60, 10),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .state<EditableTextState>(find.byType(EditableText))
            .selectionOverlay!
            .handlesAreVisible,
        isTrue,
      );
      // The cursor blinks: show it, so the image does not depend on time.
      tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable
              .showCursor
              .value =
          true;
      await tester.pump();
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/text_field_cursor_handle_$name.png'),
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('text field magnifier $name', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view
        ..physicalSize = const Size(420, 180)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: 'hello world');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 90, 20, 20),
            child: SizedBox(
              width: 300,
              child: NeoTextField(controller: controller),
            ),
          ),
          theme,
        ),
      );
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(30, 10),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/text_field_magnifier_$name.png'),
      );
      await gesture.up();
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

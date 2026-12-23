import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(NeoAvatar),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

void main() {
  testWidgets('initials in capitals on the accent, in a border', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(const NeoAvatar(semanticLabel: 'Ann Lee', initials: 'al')),
    );
    expect(find.text('AL'), findsOneWidget);
    expect(tester.getSize(find.byType(NeoAvatar)), const Size(48, 48));
    expect(_box(tester).color, _c.accent);
    expect((_box(tester).border! as Border).top.width, 3);
    final text = tester.widget<Text>(find.text('AL'));
    expect(text.style?.color, _c.onAccent);
    expect(text.style?.fontSize, closeTo(48 * 0.42, .001));
  });

  testWidgets('the sizes', (tester) async {
    for (final size in NeoAvatarSize.values) {
      await tester.pumpWidget(
        testApp(NeoAvatar(semanticLabel: 'A', initials: 'A', size: size)),
      );
      expect(tester.getSize(find.byType(NeoAvatar)).width, size.side);
    }
    expect(NeoAvatarSize.values.map((s) => s.side), [36, 48, 72]);
  });

  testWidgets('without initials, the icon', (tester) async {
    await tester.pumpWidget(testApp(const NeoAvatar(semanticLabel: 'Guest')));
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, NeoIcons.person);
    expect(icon.size, 24);
  });

  testWidgets('a photo that fails to load falls back to the initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        NeoAvatar(
          semanticLabel: 'Ann',
          initials: 'A',
          image: MemoryImage(Uint8List.fromList([0, 1, 2, 3])),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('the text scale does not grow the letters', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NeoTheme(
            data: _light,
            child: const Center(
              child: NeoAvatar(semanticLabel: 'A', initials: 'WW'),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(NeoAvatar)), const Size(48, 48));
  });

  testWidgets('read as an image with its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      testApp(const NeoAvatar(semanticLabel: 'Ann Lee', initials: 'AL')),
    );
    expect(
      tester.getSemantics(find.byType(NeoAvatar)),
      matchesSemantics(label: 'Ann Lee', isImage: true),
    );
    handle.dispose();
  });

  testWidgets('the style beats the theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const NeoAvatar(
          semanticLabel: 'A',
          initials: 'A',
          style: NeoAvatarStyle(backgroundColor: Color(0xFF00FF00)),
        ),
        theme: NeoThemeData.light(
          avatar: const NeoAvatarStyle(
            backgroundColor: Color(0xFFFF0000),
            radius: 24,
          ),
        ),
      ),
    );
    expect(_box(tester).color, const Color(0xFF00FF00));
    expect(_box(tester).borderRadius, BorderRadius.circular(24));
  });
}

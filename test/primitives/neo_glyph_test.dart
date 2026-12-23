import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

void main() {
  testWidgets('takes size and color from the icon theme', (tester) async {
    await tester.pumpWidget(
      testApp(
        const IconTheme(
          data: IconThemeData(size: 21, color: Color(0xFF00FF00)),
          child: NeoGlyph.check(),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeoGlyph)), const Size.square(21));
    expect(
      find.byType(NeoGlyph),
      paints..path(color: const Color(0xFF00FF00), strokeWidth: 3),
    );
  });

  testWidgets('explicit size and color win', (tester) async {
    await tester.pumpWidget(
      testApp(const NeoGlyph.close(size: 30, color: Color(0xFFFF0000))),
    );
    expect(tester.getSize(find.byType(NeoGlyph)), const Size.square(30));
    expect(find.byType(NeoGlyph), paints..path(color: const Color(0xFFFF0000)));
  });

  testWidgets('hidden from screen readers unless labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp(const NeoGlyph.check()));
    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    await tester.pumpWidget(
      testApp(const NeoGlyph.check(semanticLabel: 'Done')),
    );
    expect(find.bySemanticsLabel('Done'), findsOneWidget);
    handle.dispose();
  });
}

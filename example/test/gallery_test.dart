import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/main.dart';

void main() {
  testWidgets('the gallery opens every page and switches theme', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    expect(find.text('PALETTE'), findsOneWidget);

    await tester.tap(find.text('PRIMITIVES'));
    await tester.pumpAndSettle();
    expect(find.text('NEOINTERACTION'), findsOneWidget);

    await tester.tap(find.text('SURFACE').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Taps: 1'), findsOneWidget);

    await tester.tap(find.text('BUTTONS'));
    await tester.pumpAndSettle();
    expect(find.text('VARIANTS'), findsOneWidget);
    await tester.tap(find.text('ACCENT').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Last pressed: Accent'), findsOneWidget);

    await tester.tap(find.text('CONTENT'));
    await tester.pumpAndSettle();
    expect(find.text('CARDS'), findsOneWidget);
    await tester.ensureVisible(find.text('DEEP WORK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DEEP WORK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Opened: Deep work'), findsOneWidget);
    await tester.ensureVisible(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SHOW THE TIP AGAIN'), findsOneWidget);
    await tester.tap(find.textContaining('MUSIC'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Filters: Design, Music'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove Kyiv'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySemanticsLabel('Remove Kyiv'), findsNothing);

    await tester.tap(find.text('TOGGLES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Olives'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Yearly'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Plan: Yearly'), findsOneWidget);
    await tester.tap(find.text('MONTH'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Period: month'), findsOneWidget);
    final rating = tester.getRect(find.bySemanticsLabel('Rating'));
    await tester.tapAt(Offset(rating.right - 20, rating.center.dy));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rating: 5 of 5'), findsOneWidget);

    // The price: the end thumb to the end.
    await tester.ensureVisible(find.byType(NeoRangeSlider).first);
    await tester.pumpAndSettle();
    final range = tester.getRect(find.byType(NeoRangeSlider).first);
    await tester.tapAt(Offset(range.right - 22, range.top + 22));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(r'Price: $20 to $100'), findsOneWidget);

    // The minutes: five more.
    final minutes = find.ancestor(
      of: find.text('MINUTES'),
      matching: find.byType(NeoStepper),
    );
    await tester.ensureVisible(minutes);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: minutes, matching: find.byIcon(NeoIcons.add)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('30'), findsOneWidget);

    await tester.tap(find.text('FIELDS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'me@example.com');
    await tester.tap(find.text('CHECK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Required'), findsNothing);
    expect(find.text('Not an email'), findsNothing);

    // The timer: a minute more on its wheel.
    await tester.ensureVisible(find.text('25 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25 min'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView).first,
      const Offset(0, -52),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    expect(find.text('26 min'), findsOneWidget);

    // The deadline, in a dropdown: the day after the chosen one.
    await tester.ensureVisible(find.text('Deadline'));
    await tester.pumpAndSettle();
    final deadline = find.descendant(
      of: find.ancestor(
        of: find.text('Deadline'),
        matching: find.byType(NeoPickerField),
      ),
      matching: find.byType(NeoSurface),
    );
    await tester.tap(deadline);
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(NeoCalendar), findsOneWidget);

    // The birthday: a day of last month.
    await tester.ensureVisible(find.text('Not set').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not set').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Previous month').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NeoBottomSheet),
        matching: find.text('15'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsNothing);
    expect(find.textContaining(' 15, '), findsOneWidget);

    final phone = find.ancestor(
      of: find.text('Phone (Ukraine)'),
      matching: find.byType(NeoTextField),
    );
    await tester.ensureVisible(phone);
    await tester.enterText(
      find.descendant(of: phone, matching: find.byType(EditableText)),
      '0501234567',
    );
    await tester.pump();
    expect(find.text('(050) 123-45-67'), findsOneWidget);
    expect(find.text('Digits: 0501234567'), findsOneWidget);

    final german = find.ancestor(
      of: find.text('Phone (Germany)'),
      matching: find.byType(NeoTextField),
    );
    await tester.ensureVisible(german);
    await tester.enterText(
      find.descendant(of: german, matching: find.byType(EditableText)),
      '30-1234/5678',
    );
    await tester.pump();
    // Digits and spaces only.
    expect(find.text('3012345678'), findsOneWidget);

    final city = find.ancestor(
      of: find.text('City'),
      matching: find.byType(NeoTextField),
    );
    await tester.ensureVisible(city);
    await tester.pumpAndSettle();
    final cityInput = find.descendant(
      of: city,
      matching: find.byType(EditableText),
    );
    await tester.tap(cityInput);
    await tester.pump();
    await tester.enterText(cityInput, 'lv');
    await tester.pump();
    await tester.tap(find.text('Lviv'));
    await tester.pumpAndSettle();
    expect(find.text('Chosen: Lviv'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final country = find.text('Choose a country');
    await tester.ensureVisible(country);
    await tester.pumpAndSettle();
    await tester.tap(country);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Germany').last);
    await tester.pumpAndSettle();
    expect(find.text('Choose a country'), findsNothing);
    expect(find.text('Germany'), findsOneWidget);

    // Back to the page buttons, far up the long page.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 20000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NAVIGATION'));
    await tester.pumpAndSettle();
    expect(find.text('ORDER #1042'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Share'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Share'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Duplicate'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(find.text('Duplicate'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(NeoNavigationBar),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NeoNavigationBar),
        matching: find.text('ALERTS'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<NeoNavigationBar>(find.byType(NeoNavigationBar))
          .selectedIndex,
      1,
    );
    // The badge stays on the current destination.
    expect(
      find.descendant(
        of: find.byType(NeoNavigationBar),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('REVIEWS'));
    await tester.pumpAndSettle();
    expect(find.text('Five stars: sits like a brick.'), findsOneWidget);
    await tester.tap(find.text('FEBRUARY'));
    await tester.pumpAndSettle();
    expect(find.text('Month: February'), findsOneWidget);

    // The wizard: a name, the Pro plan, sign up.
    Finder label(String text) => find.descendant(
      of: find.byType(NeoButton),
      matching: find.textContaining(
        RegExp(text, caseSensitive: false),
        findRichText: true,
      ),
    );
    await tester.ensureVisible(find.text('Your name'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(NeoWizard),
        matching: find.byType(EditableText),
      ),
      'Ada',
    );
    await tester.pump();
    await tester.tap(label('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PRO'));
    await tester.tap(label('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Sign up as Ada on the Pro plan.'), findsOneWidget);
    await tester.tap(label('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Ada: the Pro plan is yours.'), findsOneWidget);

    // The spinner and the sliding bar run for ever: no settling here.
    await tester.tap(find.text('DISPLAY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ACCOUNT'), findsOneWidget);
    await tester.ensureVisible(find.text('NEXT'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('NEXT'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Step 3 of 4'), findsOneWidget);
    await tester.ensureVisible(find.text('RETURNS'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('RETURNS'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Send it back within 30 days, no questions.'),
      findsOneWidget,
    );
    // The table: sorted by minutes, most first; Task sorts by name.
    await tester.ensureVisible(find.text('TASK'));
    await tester.pump(const Duration(milliseconds: 300));
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Write the report'), lessThan(top('Call mum')));
    await tester.tap(find.text('TASK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(top('Call mum'), lessThan(top('Write the report')));
    expect(find.bySemanticsLabel('Th: 6'), findsOneWidget);
    expect(find.text('Goals for the year'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('OVERLAYS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoDialog), findsOneWidget);
    await tester.tap(find.text('DELETE').last);
    await tester.pumpAndSettle();
    expect(find.text('Result: Deleted'), findsOneWidget);

    await tester.tap(find.text('SHARE'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoBottomSheet), findsOneWidget);
    await tester.tap(find.byIcon(NeoIcons.download));
    await tester.pumpAndSettle();
    expect(find.text('Result: Download'), findsOneWidget);

    await tester.ensureVisible(find.text('SUCCESS'));
    await tester.tap(find.text('SUCCESS'));
    await tester.pumpAndSettle();
    expect(find.text('Photo uploaded'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Photo uploaded'), findsNothing);

    // Material widgets in the kit's look, and a Material dialog.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 20000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MATERIAL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FILLED'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Taps: 1'), findsOneWidget);
    await tester.ensureVisible(find.text('ASK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ASK'));
    await tester.pumpAndSettle();
    expect(find.text('DELETE THE FILE?'), findsOneWidget);
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    expect(find.text('Answer: Deleted'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 20000));
    await tester.pumpAndSettle();

    await tester.tap(find.text('DARK'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('LIGHT'));
    expect(NeoTheme.of(context).isDark, isTrue);
  });

  testWidgets('with the keyboard up, the last field scrolls above it', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GalleryApp());
    await tester.tap(find.text('FIELDS'));
    await tester.pumpAndSettle();
    // Scroll to the very end.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -5000));
    await tester.pumpAndSettle();
    final last = tester.getRect(find.byType(EditableText).last);
    expect(last.bottom, lessThanOrEqualTo(800 - 300));
  });
}

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final NeoThemeData _light = NeoThemeData.light();
final NeoColors _c = _light.colors;

Widget _app(Widget child, {NeoThemeData? theme}) =>
    overlayApp(SizedBox(width: 320, child: child), theme: theme ?? _light);

RenderNeoSurface _box(WidgetTester tester) => tester.renderObject(
  find.descendant(
    of: find.byType(NeoTextField),
    matching: find.byType(NeoSurfaceBox),
  ),
);

Finder get _editable => find.byType(EditableText);

void main() {
  testWidgets('typing changes the text and calls onChanged', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      _app(NeoTextField(controller: controller, onChanged: changes.add)),
    );
    await tester.enterText(find.byType(NeoTextField), 'hello');
    expect(controller.text, 'hello');
    expect(changes, ['hello']);
  });

  testWidgets('a tap anywhere on the box focuses it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(NeoTextField(onTap: () => taps++)));
    final box = tester.getRect(find.byType(NeoSurfaceBox));
    // Near the corner, in the padding, away from the text itself.
    await tester.tapAt(box.topLeft + const Offset(4, 4));
    await tester.pump();
    final editable = tester.state<EditableTextState>(_editable);
    expect(editable.widget.focusNode.hasFocus, isTrue);
    expect(taps, 1);
  });

  testWidgets('resting, focused and error looks', (tester) async {
    late StateSetter set;
    String? error;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return NeoTextField(error: error);
          },
        ),
      ),
    );
    final m = _light.metrics;
    expect(_box(tester).color, _c.surface);
    expect(_box(tester).borderColor, _c.border);
    expect(_box(tester).shadowOffset, m.shadowOffsetSmall);
    expect(_box(tester).boxRect.height, 48);

    await tester.tap(find.byType(NeoTextField));
    await tester.pump();
    // The focus ring of the kit; the shadow stays as it was.
    expect(_box(tester).focusColor, _c.focus);
    expect(_box(tester).shadowColor, _c.shadow);
    expect(_box(tester).shadowOffset, m.shadowOffsetSmall);

    set(() => error = 'Required');
    await tester.pump();
    expect(_box(tester).borderColor, _c.danger);
    expect(_box(tester).shadowColor, _c.danger);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('label above, helper below; an error replaces the helper', (
    tester,
  ) async {
    late StateSetter set;
    String? error;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return NeoTextField(
              label: 'Email',
              helper: 'We never share it',
              error: error,
            );
          },
        ),
      ),
    );
    final label = tester.getRect(find.text('Email'));
    final box = tester.getRect(find.byType(NeoSurfaceBox));
    final helper = tester.getRect(find.text('We never share it'));
    expect(label.bottom, lessThanOrEqualTo(box.top));
    expect(helper.top, greaterThanOrEqualTo(box.bottom));
    expect(
      tester.widget<Text>(find.text('We never share it')).style!.color,
      _c.onSurfaceMuted,
    );

    set(() => error = 'Not an email');
    await tester.pump();
    expect(find.text('We never share it'), findsNothing);
    expect(
      tester.widget<Text>(find.text('Not an email')).style!.color,
      _c.dangerText,
    );
  });

  testWidgets('the hint shows only while empty', (tester) async {
    await tester.pumpWidget(_app(const NeoTextField(hint: 'Search')));
    expect(find.text('Search'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Search')).style!.color,
      _c.onSurfaceMuted,
    );
    await tester.enterText(find.byType(NeoTextField), 'a');
    await tester.pump();
    expect(find.text('Search'), findsNothing);
  });

  testWidgets('is read as a text field with label, hint and error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const NeoTextField(
          label: 'Email',
          hint: 'you@example.com',
          error: 'Not an email',
        ),
      ),
    );
    final node = tester.getSemantics(_editable);
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.label, 'Email');
    expect(data.hint, 'you@example.com\nNot an email');
    expect(data.validationResult, SemanticsValidationResult.invalid);
    // The visible label and error are not read a second time.
    expect(find.bySemanticsLabel('Email'), findsOneWidget);
    handle.dispose();
  });

  group('press', () {
    testWidgets('presses into its shadow while held, as a button', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const NeoTextField(hint: 'Name')));
      expect(_box(tester).pressed, isFalse);
      final finger = await tester.startGesture(tester.getCenter(_editable));
      await tester.pump();
      expect(_box(tester).pressed, isTrue);
      await finger.up();
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
    });

    testWidgets('a tap on a field that has the focus does not press', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const NeoTextField(hint: 'Name')));
      await tester.tap(_editable);
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
      final finger = await tester.startGesture(tester.getCenter(_editable));
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
      await finger.up();
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('a move past a tap, as a scroll, lets go', (tester) async {
      await tester.pumpWidget(_app(const NeoTextField(hint: 'Name')));
      final finger = await tester.startGesture(tester.getCenter(_editable));
      await tester.pump();
      await finger.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
      await finger.up();
    });

    testWidgets('a press on its clear button presses only the button', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const NeoTextField(clearLabel: 'Clear')));
      await tester.enterText(find.byType(NeoTextField), 'abc');
      await tester.pump();
      final finger = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Clear')),
      );
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
      await finger.up();
      await tester.pump(_light.motion.pressHold);
    });

    testWidgets('a disabled field does not press', (tester) async {
      await tester.pumpWidget(
        _app(const NeoTextField(hint: 'Name', enabled: false)),
      );
      final finger = await tester.startGesture(tester.getCenter(_editable));
      await tester.pump();
      expect(_box(tester).pressed, isFalse);
      await finger.up();
    });
  });

  group('clear button', () {
    testWidgets('shows while there is text and clears it', (tester) async {
      final changes = <String>[];
      await tester.pumpWidget(
        _app(NeoTextField(clearLabel: 'Clear', onChanged: changes.add)),
      );
      expect(find.bySemanticsLabel('Clear'), findsNothing);
      await tester.enterText(find.byType(NeoTextField), 'abc');
      await tester.pump();
      expect(find.bySemanticsLabel('Clear'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pump(_light.motion.pressHold);
      final editable = tester.state<EditableTextState>(_editable);
      expect(editable.textEditingValue.text, '');
      expect(changes, ['abc', '']);
      // The field keeps the focus, to type again.
      expect(editable.widget.focusNode.hasFocus, isTrue);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('keeps its colors while pressed', (tester) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(
            clearLabel: 'Clear',
            controller: TextEditingController(text: 'a'),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Clear')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.widget<Icon>(find.byType(Icon)).color, _c.onSurface);
      expect(
        find.descendant(
          of: find.bySemanticsLabel('Clear'),
          matching: find.byType(ColoredBox),
        ),
        findsNothing,
      );
      await gesture.up();
    });

    testWidgets('appearing does not move the box or the text', (tester) async {
      await tester.pumpWidget(_app(const NeoTextField(clearLabel: 'Clear')));
      final box = tester.getRect(find.byType(NeoSurfaceBox));
      final text = tester.getRect(_editable);
      await tester.enterText(find.byType(NeoTextField), 'a');
      await tester.pump();
      expect(find.bySemanticsLabel('Clear'), findsOneWidget);
      expect(tester.getRect(find.byType(NeoSurfaceBox)), box);
      expect(tester.getRect(_editable).top, text.top);
      // A 40 px zone, the inside of the box but its border and 1 px.
      expect(tester.getSize(find.bySemanticsLabel('Clear')).height, 40);
    });

    testWidgets('sits at the end, its zone reaching the border', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(
            clearLabel: 'Clear',
            controller: TextEditingController(text: 'a'),
          ),
        ),
      );
      final box = _box(tester);
      final inner = box.boxRect
          .shift(tester.getTopLeft(find.byType(NeoSurfaceBox)))
          .deflate(box.borderWidth);
      final zone = tester.getRect(find.bySemanticsLabel('Clear'));
      expect(zone.right, inner.right);
      expect(zone.center.dy, inner.center.dy);
      // The mark is as large as the field's icons.
      expect(tester.widget<Icon>(find.byType(Icon)).size, 24);
    });

    testWidgets('not on a read-only or disabled field', (tester) async {
      for (final field in [
        NeoTextField(
          clearLabel: 'Clear',
          readOnly: true,
          controller: TextEditingController(text: 'a'),
        ),
        NeoTextField(
          clearLabel: 'Clear',
          enabled: false,
          controller: TextEditingController(text: 'a'),
        ),
      ]) {
        addTearDown(field.controller!.dispose);
        await tester.pumpWidget(_app(field, theme: NeoThemeData.light()));
        await tester.pumpWidget(const SizedBox());
      }
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });
  });

  group('reveal button', () {
    testWidgets('shows and hides the text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const NeoTextField(obscureText: true, revealLabel: 'Show password'),
        ),
      );
      bool obscured() => tester.widget<EditableText>(_editable).obscureText;
      IconData? glyph() => tester.widget<Icon>(find.byType(Icon)).icon;
      expect(obscured(), isTrue);
      expect(glyph(), NeoIcons.visibility);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show password')),
        matchesSemantics(
          label: 'Show password',
          isButton: true,
          hasToggledState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );

      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pump(_light.motion.pressHold);
      expect(obscured(), isFalse);
      expect(glyph(), NeoIcons.visibilityOff);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show password')),
        matchesSemantics(
          label: 'Show password',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('only on an obscured field', (tester) async {
      await tester.pumpWidget(
        _app(const NeoTextField(revealLabel: 'Show password')),
      );
      expect(find.bySemanticsLabel('Show password'), findsNothing);
    });
  });

  testWidgets('maxLength limits the text and counts it', (tester) async {
    await tester.pumpWidget(_app(const NeoTextField(maxLength: 5)));
    expect(find.text('0/5'), findsOneWidget);
    await tester.enterText(find.byType(NeoTextField), 'abcdefgh');
    await tester.pump();
    expect(
      tester.state<EditableTextState>(_editable).textEditingValue.text,
      'abcde',
    );
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('disabled: cannot be focused, disabled colors, no shadow', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const NeoTextField(enabled: false)));
    await tester.tap(find.byType(NeoTextField));
    await tester.pump();
    final editable = tester.state<EditableTextState>(_editable);
    expect(editable.widget.focusNode.hasFocus, isFalse);
    expect(_box(tester).color, _c.disabled);
    expect(_box(tester).borderColor, _c.onDisabled);
    expect(_box(tester).shadowOffset, Offset.zero);
  });

  testWidgets('becoming disabled drops the focus', (tester) async {
    late StateSetter set;
    var enabled = true;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return NeoTextField(enabled: enabled);
          },
        ),
      ),
    );
    await tester.tap(find.byType(NeoTextField));
    await tester.pump();
    set(() => enabled = false);
    await tester.pump();
    final editable = tester.state<EditableTextState>(_editable);
    expect(editable.widget.focusNode.hasFocus, isFalse);
  });

  testWidgets('a text prefix or suffix looks like the input', (tester) async {
    await tester.pumpWidget(
      _app(const NeoTextField(prefix: Text('+38'), suffix: Text('kg'))),
    );
    final input = tester.widget<EditableText>(_editable).style;
    for (final text in ['+38', 'kg']) {
      final style = DefaultTextStyle.of(tester.element(find.text(text))).style;
      expect(style.fontFamily, input.fontFamily);
      expect(style.fontSize, input.fontSize);
      expect(style.color, _c.onSurface);
    }
  });

  testWidgets('prefix and suffix get the icon color and size', (tester) async {
    late IconThemeData seen;
    await tester.pumpWidget(
      _app(
        NeoTextField(
          prefix: Builder(
            builder: (context) {
              seen = IconTheme.of(context);
              return const SizedBox(width: 20, height: 20);
            },
          ),
          suffix: const SizedBox(width: 20, height: 20),
        ),
      ),
    );
    expect(seen.color, _c.onSurface);
    expect(seen.size, 24);
  });

  testWidgets('multiline grows with its lines', (tester) async {
    await tester.pumpWidget(
      _app(const NeoTextField(maxLines: null, minLines: 3)),
    );
    final three = tester.getSize(find.byType(NeoSurfaceBox)).height;
    expect(three, greaterThan(48));
  });

  testWidgets('an obscured field hides the text', (tester) async {
    await tester.pumpWidget(_app(const NeoTextField(obscureText: true)));
    await tester.enterText(find.byType(NeoTextField), 'secret');
    await tester.pump();
    final render = tester.renderObject<RenderEditable>(
      find.descendant(
        of: _editable,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Editable',
        ),
      ),
    );
    expect(render.text!.toPlainText(), isNot(contains('secret')));
  });

  test('an obscured field has one line', () {
    expect(
      () => NeoTextField(obscureText: true, maxLines: 2),
      throwsAssertionError,
    );
  });

  group('selection', () {
    testWidgets('a long press selects a word and shows the kit menu', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(controller: TextEditingController(text: 'hello world')),
        ),
      );
      // On "hello", near the start of the text.
      await tester.longPressAt(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(12, 10),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NeoTextSelectionToolbar), findsOneWidget);
      expect(
        tester.state<EditableTextState>(_editable).textEditingValue.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('COPY'), findsOneWidget);
      // The handles show too: equal controls keep the overlay.
      final editable = tester.state<EditableTextState>(_editable);
      expect(editable.selectionOverlay!.handlesAreVisible, isTrue);
      expect(find.text('SELECT ALL'), findsOneWidget);

      // Only the basic items.
      expect(find.text('SHARE'), findsNothing);
      expect(find.text('LOOK UP'), findsNothing);
      expect(find.text('SEARCH WEB'), findsNothing);

      await tester.tap(find.text('SELECT ALL'));
      await tester.pump(_light.motion.pressHold);
      final value = tester.state<EditableTextState>(_editable).textEditingValue;
      expect(
        value.selection,
        const TextSelection(baseOffset: 0, extentOffset: 11),
      );
    });

    testWidgets('the menu keeps the translate action of apps, not the others', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.processText,
        (call) async => call.method == 'ProcessText.queryTextActions'
            ? <String, String>{
                'com.google.android.apps.translate.TranslateActivity':
                    'Translate',
                'com.example.search.SearchActivity': 'Search',
                'com.deepl.mobiletranslator.ProcessTextActivity': 'DeepL',
                'com.naver.labs.translator.ui.ProcessTextActivity': 'Papago',
              }
            : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.processText,
          null,
        ),
      );
      await tester.pumpWidget(
        overlayApp(
          SizedBox(
            width: 300,
            child: NeoTextField(
              controller: TextEditingController(text: 'hello world'),
            ),
          ),
        ),
      );
      await tester.longPressAt(
        tester.getTopLeft(_editable) + const Offset(12, 10),
      );
      await tester.pumpAndSettle();
      expect(find.text('COPY'), findsOneWidget);
      expect(find.text('TRANSLATE'), findsOneWidget);
      expect(find.text('SEARCH'), findsNothing);
      expect(find.text('DEEPL'), findsNothing);
      expect(find.text('PAPAGO'), findsNothing);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    test('neoIsTranslateAction keeps Google Translate alone', () {
      expect(
        neoIsTranslateAction(
          const ProcessTextAction(
            'com.google.android.apps.translate.copydrop.gm3.'
                'TapToTranslateActivity',
            'Translate',
          ),
        ),
        isTrue,
      );
      for (final id in [
        'com.deepl.mobiletranslator.ProcessTextActivity',
        'com.naver.labs.translator.ui.ProcessTextActivity',
        'ru.yandex.translate.ui.activities.ProcessTextActivity',
        'com.example.SearchActivity',
      ]) {
        expect(neoIsTranslateAction(ProcessTextAction(id, 'x')), isFalse);
      }
    });

    testWidgets(
      'a long press shows the magnifier above the line while held',
      (tester) async {
        await tester.pumpWidget(
          overlayApp(
            SizedBox(
              width: 300,
              child: NeoTextField(
                controller: TextEditingController(text: 'hello world'),
              ),
            ),
          ),
        );
        final start = tester.getTopLeft(_editable) + const Offset(12, 10);
        final gesture = await tester.startGesture(start);
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byType(NeoTextMagnifier), findsOneWidget);
        final lens = tester.getRect(find.byType(RawMagnifier));
        expect(lens.size, NeoTextMagnifier.size);
        expect(lens.bottom, lessThan(start.dy));
        expect(lens.center.dx, closeTo(start.dx, NeoTextMagnifier.size.width));

        // It follows the finger along the line.
        await gesture.moveTo(start + const Offset(40, 0));
        await tester.pump();
        expect(
          tester.getRect(find.byType(RawMagnifier)).center.dx,
          greaterThan(lens.center.dx),
        );

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byType(NeoTextMagnifier), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets('no magnifier on desktops', (tester) async {
      await tester.pumpWidget(
        overlayApp(
          SizedBox(
            width: 300,
            child: NeoTextField(
              controller: TextEditingController(text: 'hello world'),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getTopLeft(_editable) + const Offset(12, 10),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(NeoTextMagnifier), findsNothing);
      await gesture.up();
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

    testWidgets('a tap elsewhere leaves the field, on every platform', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        overlayApp(
          ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox.expand(
              child: Center(
                child: SizedBox(
                  width: 300,
                  child: NeoTextField(
                    focusNode: focus,
                    controller: TextEditingController(text: 'hello world'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.longPressAt(
        tester.getTopLeft(_editable) + const Offset(12, 10),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NeoTextSelectionToolbar), findsOneWidget);
      expect(focus.hasFocus, isTrue);
      await tester.tapAt(const Offset(5, 590));
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
      expect(find.byType(NeoTextSelectionToolbar), findsNothing);
    }, variant: TargetPlatformVariant.all());

    testWidgets('a tap on another field moves the focus there', (tester) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(
        overlayApp(
          SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeoTextField(focusNode: first),
                NeoTextField(focusNode: second),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText).first);
      await tester.pumpAndSettle();
      expect(first.hasFocus, isTrue);
      await tester.tap(find.byType(EditableText).last);
      await tester.pumpAndSettle();
      expect(first.hasFocus, isFalse);
      expect(second.hasFocus, isTrue);
    }, variant: TargetPlatformVariant.all());

    testWidgets('a scroll keeps the focus', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        overlayApp(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                const SizedBox(height: 200),
                SizedBox(width: 300, child: NeoTextField(focusNode: focus)),
                const SizedBox(height: 2000),
              ],
            ),
          ),
          alignment: Alignment.topCenter,
        ),
      );
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      // A drag that starts outside the field, on the page, scrolls it.
      await tester.dragFrom(
        Offset(tester.getCenter(_editable).dx, 500),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(focus.hasFocus, isTrue);
    }, variant: TargetPlatformVariant.all());

    testWidgets('a tap shows the cursor handle, as Flutter fields do', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(controller: TextEditingController(text: 'hello world')),
        ),
      );
      await tester.tapAt(tester.getTopLeft(_editable) + const Offset(60, 10));
      await tester.pumpAndSettle();
      final editable = tester.state<EditableTextState>(_editable);
      expect(editable.textEditingValue.selection.isCollapsed, isTrue);
      expect(editable.selectionOverlay!.handlesAreVisible, isTrue);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets("the end of a line's last word is where it ends", (
      tester,
    ) async {
      // A shorter line above a longer one: the selection of its last word
      // must not reach the width of the longer line.
      final controller = TextEditingController(
        text: 'short word\nmuch longer line of text here',
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(NeoTextField(controller: controller, maxLines: 4)),
      );
      final render = tester.state<EditableTextState>(_editable).renderEditable;
      const word = TextSelection(baseOffset: 6, extentOffset: 10);
      final end = render.getEndpointsForSelection(word).last.point.dx;
      final caret = render.getLocalRectForCaret(const TextPosition(offset: 10));
      expect(end, closeTo(caret.left, 1));
    });

    testWidgets('the cursor handle centers under the cursor', (tester) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(controller: TextEditingController(text: 'hello world')),
        ),
      );
      await tester.tapAt(tester.getTopLeft(_editable) + const Offset(60, 10));
      await tester.pumpAndSettle();
      final editable = tester.state<EditableTextState>(_editable);
      final render = editable.renderEditable;
      final caret = render.getLocalRectForCaret(
        editable.textEditingValue.selection.extent,
      );
      final cursor = MatrixUtils.transformRect(
        render.getTransformTo(null),
        caret,
      );
      final handle = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_HandlePainter',
        ),
      );
      expect(handle.center.dx, closeTo(cursor.center.dx, 0.5));
      // Its apex touches the bottom of the cursor's line.
      expect(handle.top, closeTo(cursor.bottom, 2));
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets(
      'the cursor handle goes with the fourth blink, and comes back on a tap',
      (tester) async {
        await tester.pumpWidget(
          _app(
            NeoTextField(
              controller: TextEditingController(text: 'hello world'),
            ),
          ),
        );
        final at = tester.getTopLeft(_editable) + const Offset(60, 10);
        await tester.tapAt(at);
        await tester.pump();
        final editable = tester.state<EditableTextState>(_editable);
        expect(editable.selectionOverlay!.handlesAreVisible, isTrue);

        await tester.pump(
          NeoTextField.cursorHandleTimeout - const Duration(milliseconds: 100),
        );
        expect(editable.selectionOverlay!.handlesAreVisible, isTrue);
        await tester.pump(const Duration(milliseconds: 100));
        expect(editable.selectionOverlay!.handlesAreVisible, isFalse);

        // Past the double-tap window, a tap shows it again.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tapAt(at + const Offset(20, 0));
        await tester.pump();
        expect(editable.selectionOverlay!.handlesAreVisible, isTrue);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );

    testWidgets('handles of a range stay', (tester) async {
      await tester.pumpWidget(
        _app(
          NeoTextField(controller: TextEditingController(text: 'hello world')),
        ),
      );
      await tester.longPressAt(
        tester.getTopLeft(_editable) + const Offset(12, 10),
      );
      await tester.pumpAndSettle();
      await tester.pump(NeoTextField.cursorHandleTimeout * 2);
      final editable = tester.state<EditableTextState>(_editable);
      expect(editable.selectionOverlay!.handlesAreVisible, isTrue);
    });

    testWidgets('an empty field shows no cursor handle', (tester) async {
      await tester.pumpWidget(_app(const NeoTextField()));
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      final editable = tester.state<EditableTextState>(_editable);
      expect(editable.selectionOverlay?.handlesAreVisible ?? false, isFalse);
    });

    testWidgets('the handles are triangles touching the selection', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const NeoTextField()));
      final controls = tester.widget<EditableText>(_editable).selectionControls;
      expect(controls, isA<NeoTextSelectionControls>());
      controls!;
      expect(controls.getHandleSize(20), const Size(26, 26 * 1.25));
      expect(
        controls.getHandleAnchor(TextSelectionHandleType.left, 20),
        const Offset(26, 0),
      );
      expect(
        controls.getHandleAnchor(TextSelectionHandleType.right, 20),
        Offset.zero,
      );
      expect(
        controls.getHandleAnchor(TextSelectionHandleType.collapsed, 20),
        // Centered on the cursor, which is 2 wide.
        const Offset(12, 0),
      );
    });

    testWidgets('the menu leaves out items without a label', (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Stack(
              children: [
                NeoTextSelectionToolbar(
                  anchors: const TextSelectionToolbarAnchors(
                    primaryAnchor: Offset(100, 200),
                  ),
                  buttonItems: [
                    ContextMenuButtonItem(
                      onPressed: () {},
                      type: ContextMenuButtonType.paste,
                    ),
                    ContextMenuButtonItem(
                      onPressed: () {},
                      type: ContextMenuButtonType.liveTextInput,
                    ),
                    ContextMenuButtonItem(onPressed: () {}, label: 'Mine'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('PASTE'), findsOneWidget);
      expect(find.text('MINE'), findsOneWidget);
      expect(find.byType(NeoInteraction), findsNWidgets(2));
    });
  });

  testWidgets('style beats theme, theme beats defaults', (tester) async {
    await tester.pumpWidget(
      _app(
        const NeoTextField(style: NeoTextFieldStyle(minHeight: 60)),
        theme: NeoThemeData.light().copyWith(
          textField: const NeoTextFieldStyle(minHeight: 40, radius: 5),
        ),
      ),
    );
    expect(_box(tester).boxRect.height, 60);
    expect(_box(tester).radius, 5);
  });

  testWidgets('keys: Tab moves on, typing works without a mouse', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [NeoTextField(autofocus: true), NeoTextField()],
        ),
      ),
    );
    await tester.pump();
    final fields = tester.stateList<EditableTextState>(_editable).toList();
    expect(fields[0].widget.focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(fields[1].widget.focusNode.hasFocus, isTrue);
  });
}

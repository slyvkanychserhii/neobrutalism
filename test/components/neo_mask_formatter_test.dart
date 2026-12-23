import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/app.dart';

final _phone = NeoMaskFormatter('(###) ###-##-##');
final _date = NeoMaskFormatter('##.##.####');

TextEditingValue _v(String text, [int? caret]) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: caret ?? text.length),
);

// Types [chars] one by one at the end, as a keyboard does.
TextEditingValue _type(NeoMaskFormatter f, String chars, [String from = '']) {
  var value = _v(from);
  for (final char in chars.split('')) {
    value = f.formatEditUpdate(value, _v(value.text + char));
  }
  return value;
}

// Backspace at [caret].
TextEditingValue _backspace(NeoMaskFormatter f, String text, int caret) =>
    f.formatEditUpdate(
      _v(text, caret),
      _v(text.substring(0, caret - 1) + text.substring(caret), caret - 1),
    );

void main() {
  group('typing', () {
    test('fills the slots and adds the fixed characters', () {
      final value = _type(_phone, '0501234567');
      expect(value.text, '(050) 123-45-67');
      expect(value.selection, const TextSelection.collapsed(offset: 15));
    });

    test('fixed characters show once a character after them comes', () {
      expect(_type(_date, '1').text, '1');
      expect(_type(_date, '12').text, '12');
      expect(_type(_date, '123').text, '12.3');
      expect(_type(_phone, '0').text, '(0');
    });

    test('fixed characters typed by hand are dropped', () {
      expect(_type(_date, '12.03.2024').text, '12.03.2024');
      expect(_type(_date, '12032024').text, '12.03.2024');
      expect(_type(_date, '12.').text, '12');
      expect(_type(_phone, '(050) 1').text, '(050) 1');
    });

    test('every digit is a digit: nothing is guessed', () {
      expect(_type(_phone, '3').text, '(3');
      expect(_type(_phone, '8').text, '(8');
      expect(_type(_phone, '3809').text, '(380) 9');
    });

    test('characters a slot does not take are dropped', () {
      expect(_type(_date, '1a2-').text, '12');
      expect(_type(NeoMaskFormatter('AA-##'), 'a1b23c4').text, 'ab-23');
    });

    test('never longer than the mask', () {
      expect(_type(_date, '1203202499').text, '12.03.2024');
    });

    test('in the middle, keeps the caret after what was typed', () {
      // "12.3|" → caret after "12", type "5".
      final value = _date.formatEditUpdate(_v('12.3', 2), _v('125.3', 3));
      expect(value.text, '12.53');
      expect(value.selection.baseOffset, 4);
    });
  });

  group('pasting', () {
    test('a whole formatted value', () {
      final value = _phone.formatEditUpdate(_v(''), _v('(050) 123-45-67'));
      expect(value.text, '(050) 123-45-67');
    });

    test('a value with or without the fixed characters', () {
      for (final pasted in ['0501234567', '050 123 45 67', '(050) 123-45-67']) {
        expect(
          _phone.formatEditUpdate(_v(''), _v(pasted)).text,
          '(050) 123-45-67',
          reason: pasted,
        );
      }
    });

    test('a value too long loses its end', () {
      expect(
        _phone.formatEditUpdate(_v(''), _v('+380501234567')).text,
        '(380) 501-23-45',
      );
    });

    test('a value with other separators', () {
      expect(
        _date.formatEditUpdate(_v(''), _v('12/03/2024')).text,
        '12.03.2024',
      );
    });

    test('over a selection', () {
      final value = _date.formatEditUpdate(
        const TextEditingValue(
          text: '12.03.2024',
          selection: TextSelection(baseOffset: 0, extentOffset: 5),
        ),
        _v('3112.2024', 4),
      );
      expect(value.text, '31.12.2024');
      expect(value.selection.baseOffset, 6);
    });
  });

  group('erasing', () {
    test('the last character', () {
      final value = _backspace(_date, '12.3', 4);
      expect(value.text, '12');
      expect(value.selection.baseOffset, 2);
    });

    test('a fixed character erases the slot character before it', () {
      // "12.|34" → backspace erases "." and so "2".
      final value = _backspace(_date, '12.34', 3);
      expect(value.text, '13.4');
      expect(value.selection.baseOffset, 1);
    });

    test('the delete key on a fixed character erases the one after it', () {
      // "12|.34" → delete erases "." and so "3".
      final value = _date.formatEditUpdate(_v('12.34', 2), _v('1234', 2));
      expect(value.text, '12.4');
      // Before the next digit, past the dot.
      expect(value.selection.baseOffset, 3);
    });

    test('a character in the middle moves the rest back', () {
      // "12.0|3" → the caret stays after the dot.
      final value = _backspace(_date, '12.03.2024', 4);
      expect(value.text, '12.32.024');
      expect(value.selection.baseOffset, 3);
    });

    test('the first slot keeps the caret after the fixed start', () {
      final value = _backspace(_phone, '(050) 1', 2);
      expect(value.text, '(501');
      expect(value.selection.baseOffset, 1);
    });

    test('a fixed start is not erased', () {
      final value = _backspace(_phone, '(050) 1', 1);
      expect(value.text, '(050) 1');
    });

    test('everything', () {
      expect(_backspace(_phone, '(0', 2).text, '');
    });
  });

  test('text set in code is read whole on the next edit', () {
    final value = _date.formatEditUpdate(_v('12032024'), _v('120320245'));
    expect(value.text, '12.03.2024');
  });

  test('unmask, isComplete, format, hint and length', () {
    expect(_phone.unmask('(050) 123-45-67'), '0501234567');
    expect(_phone.isComplete('(050) 123-45-67'), isTrue);
    expect(_phone.isComplete('(050) 123-45-6'), isFalse);
    expect(_date.format('12032024'), '12.03.2024');
    expect(_date.hint(), '__.__.____');
    expect(_phone.hint('•'), '(•••) •••-••-••');
    expect(_date.length, 8);
  });

  test('custom slots', () {
    final hex = NeoMaskFormatter('#HH', slots: {'H': RegExp('[0-9a-f]')});
    expect(_type(hex, '#a9g').text, '#a9');
  });

  test('equal by mask and slots', () {
    expect(NeoMaskFormatter('##'), NeoMaskFormatter('##'));
    expect(NeoMaskFormatter('##').hashCode, NeoMaskFormatter('##').hashCode);
    expect(NeoMaskFormatter('##'), isNot(NeoMaskFormatter('###')));
    expect(
      NeoMaskFormatter('##'),
      isNot(NeoMaskFormatter('##', slots: {'#': RegExp('[0-1]')})),
    );
  });

  testWidgets('in a NeoTextField', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      overlayApp(
        SizedBox(
          width: 300,
          child: NeoTextField(controller: controller, inputFormatters: [_date]),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), '1');
    await tester.enterText(find.byType(EditableText), '12');
    await tester.enterText(find.byType(EditableText), '123');
    expect(controller.text, '12.3');
    await tester.enterText(find.byType(EditableText), '12.30');
    await tester.enterText(find.byType(EditableText), '12.30a');
    expect(controller.text, '12.30');
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Formats input by a template, for an `inputFormatters` list of a text
/// field: a phone number, a date, a card number.
///
/// In [mask], a character that is a key of [slots] takes one typed
/// character its pattern accepts: by default `#` a digit, `A` a letter and
/// `*` either. Every other character is fixed and comes by itself:
///
/// ```dart
/// NeoTextField(
///   label: 'Phone',
///   prefix: Text('+38'),
///   hint: '(___) ___-__-__',
///   keyboardType: TextInputType.phone,
///   inputFormatters: [NeoMaskFormatter('(###) ###-##-##')],
/// )
/// ```
///
/// * Typed, pasted or autofilled text keeps the characters the slots take,
///   in order: anything else, fixed characters typed by hand included, is
///   dropped (`12/03/2024` gives `12.03.2024`). Nothing is guessed.
/// * A start that never changes, such as a country code, is not part of
///   the mask: give it to the field as its `prefix`.
/// * Fixed characters show once a character after them is typed, so the
///   text never ends in them and erasing is plain.
/// * Erasing a fixed character erases the slot character before it (after
///   it, with the delete key).
/// * The text is never longer than the mask: what does not fit is dropped
///   from the end.
///
/// [unmask] gives the slot characters alone, [isComplete] tells whether
/// every slot is filled, and [format] puts them back in the template.
@immutable
class NeoMaskFormatter extends TextInputFormatter {
  /// Creates a formatter for [mask], with [slots] (by default
  /// [defaultSlots]) for the characters that take input.
  NeoMaskFormatter(this.mask, {Map<String, RegExp>? slots})
    : slots = slots ?? defaultSlots,
      assert(mask.isNotEmpty, 'The mask is empty.');

  /// `#` a digit, `A` a letter of any script, `*` a letter or a digit.
  static final Map<String, RegExp> defaultSlots = {
    '#': RegExp('[0-9]'),
    'A': RegExp(r'\p{L}', unicode: true),
    '*': RegExp(r'[\p{L}0-9]', unicode: true),
  };

  /// The template, such as `##.##.####`.
  final String mask;

  /// The mask characters that take input, with what each accepts: one
  /// character, matched whole.
  final Map<String, RegExp> slots;

  bool _isSlot(int m) => slots.containsKey(mask[m]);

  bool _accepts(int m, String char) => slots[mask[m]]!.hasMatch(char);

  /// How many characters the mask takes.
  int get length {
    var count = 0;
    for (var m = 0; m < mask.length; m++) {
      if (_isSlot(m)) count++;
    }
    return count;
  }

  /// The mask with every slot shown as [fill]: a hint for the field, such
  /// as `__.__.____`.
  String hint([String fill = '_']) {
    final hint = StringBuffer();
    for (var m = 0; m < mask.length; m++) {
      hint.write(_isSlot(m) ? fill : mask[m]);
    }
    return hint.toString();
  }

  /// The slot characters of [text], read against the mask.
  String unmask(String text) => _read(text, 0);

  /// Whether [text] fills every slot of the mask.
  bool isComplete(String text) => _layout(unmask(text)).ends.length == length;

  /// [raw] put in the template: slot characters in order, each fixed
  /// character before the last of them. What does not fit is dropped.
  String format(String raw) => _layout(raw).text;

  // Reads text against the mask from position [start]: a slot takes a
  // character it accepts and drops others; fixed characters take nothing,
  // so typed ones are dropped as well. Nothing is guessed.
  String _read(String text, int start) {
    final raw = StringBuffer();
    var m = start;
    for (var t = 0; t < text.length && m < mask.length;) {
      final char = text[t];
      if (!_isSlot(m)) {
        m++;
      } else {
        if (_accepts(m, char)) {
          raw.write(char);
          m++;
        }
        t++;
      }
    }
    return raw.toString();
  }

  // The text for [raw], and where each slot character placed ends.
  ({String text, List<int> ends}) _layout(String raw) {
    final text = StringBuffer();
    final pending = StringBuffer();
    final ends = <int>[];
    var r = 0;
    for (var m = 0; m < mask.length && r < raw.length; m++) {
      if (!_isSlot(m)) {
        pending.write(mask[m]);
        continue;
      }
      while (r < raw.length && !_accepts(m, raw[r])) {
        r++;
      }
      if (r == raw.length) break;
      text.write(pending);
      pending.clear();
      text.write(raw[r++]);
      ends.add(text.length);
    }
    return (text: text.toString(), ends: ends);
  }

  // The number of slots in mask[from, to).
  int _slotsIn(int from, int to) {
    var count = 0;
    for (var m = from; m < to && m < mask.length; m++) {
      if (_isSlot(m)) count++;
    }
    return count;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final old = oldValue.text;
    final now = newValue.text;
    if (old == now && format(unmask(now)) == now) return newValue;

    final oldRaw = unmask(old);
    final String raw;
    final int caret;
    if (format(oldRaw) != old) {
      // Text the mask did not make (set in code): read it all.
      raw = unmask(now);
      final end = newValue.selection.isValid
          ? newValue.selection.extentOffset.clamp(0, now.length)
          : now.length;
      caret = unmask(now.substring(0, end)).length;
    } else {
      // The edit: what replaced old[p, old.length - s].
      final shorter = old.length < now.length ? old.length : now.length;
      var p = 0;
      while (p < shorter && old[p] == now[p]) {
        p++;
      }
      var s = 0;
      while (s < shorter - p &&
          old[old.length - 1 - s] == now[now.length - 1 - s]) {
        s++;
      }
      final inserted = now.substring(p, now.length - s);
      var before = _slotsIn(0, p);
      var removed = _slotsIn(p, old.length - s);
      if (inserted.isEmpty && removed == 0 && old.length - s > p) {
        // Only fixed characters erased: erase the slot character next to
        // them, after with the delete key, before with backspace.
        final forward =
            oldValue.selection.isCollapsed && oldValue.selection.end == p;
        if (forward) {
          if (before < oldRaw.length) removed = 1;
        } else if (before > 0) {
          before--;
          removed = 1;
        }
      }
      final added = _read(inserted, p);
      raw =
          oldRaw.substring(0, before) +
          added +
          oldRaw.substring(before + removed);
      caret = before + added.length;
    }

    final layout = _layout(raw);
    // Before the next slot character, past the fixed ones before it; at
    // the end, after the last one.
    final ends = layout.ends;
    final placed = caret.clamp(0, ends.length);
    final offset = placed < ends.length
        ? ends[placed] - 1
        : (placed == 0 ? 0 : ends.last);
    return TextEditingValue(
      text: layout.text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NeoMaskFormatter &&
      other.mask == mask &&
      mapEquals(
        {for (final e in other.slots.entries) e.key: e.value.pattern},
        {for (final e in slots.entries) e.key: e.value.pattern},
      );

  @override
  int get hashCode => Object.hash(
    mask,
    Object.hashAllUnordered([
      for (final e in slots.entries) Object.hash(e.key, e.value.pattern),
    ]),
  );

  @override
  String toString() => 'NeoMaskFormatter($mask)';
}

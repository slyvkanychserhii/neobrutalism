import 'package:flutter_test/flutter_test.dart';

/// Checks that an immutable theme class handles every one of its fields in
/// `copyWith`, `lerp`, `==` and `hashCode`.
///
/// [a] and [b] must differ in every field. [withField] maps each field name
/// to `a.copyWith(<field>: b.<field>)`; it must list every field.
/// [withAll] is `a.copyWith(<every field>: b.<field>)`.
void testValueClass<T extends Object>({
  required T a,
  required T b,
  required T Function() copyNone,
  required T Function() withAll,
  required Map<String, T Function()> withField,
  T Function(T a, T b, double t)? lerp,
}) {
  group('$T value semantics', () {
    test('copyWith() with no arguments returns an equal value', () {
      final copy = copyNone();
      expect(copy, a);
      expect(copy.hashCode, a.hashCode);
    });

    test('copyWith with every field of b returns b', () {
      final copy = withAll();
      expect(copy, b);
      expect(copy.hashCode, b.hashCode);
    });

    for (final MapEntry(key: field, value: change) in withField.entries) {
      test('$field: copyWith replaces it and == / hashCode see it', () {
        final changed = change();
        expect(changed, isNot(a), reason: '$field ignored by copyWith or ==');
        expect(changed.hashCode, isNot(a.hashCode), reason: 'hashCode');
        expect(changed, isNot(b), reason: 'copyWith changed other fields');
      });

      if (lerp != null) {
        test('$field: lerp interpolates it', () {
          final changed = change();
          expect(lerp(a, changed, 1), changed);
          expect(lerp(changed, a, 1), a);
        });
      }
    }

    if (lerp != null) {
      test('lerp returns the ends at 0 and 1', () {
        expect(lerp(a, b, 0), a);
        expect(lerp(a, b, 1), b);
        expect(lerp(a, a, 0.5), a);
      });
    }
  });
}

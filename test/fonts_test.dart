import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('bundled fonts', () {
    for (final name in ['Oswald', 'Manrope']) {
      test('$name font and its OFL license are present', () {
        expect(File('assets/fonts/$name.ttf').existsSync(), isTrue);
        expect(File('assets/fonts/OFL-$name.txt').existsSync(), isTrue);
      });
    }
  });
}

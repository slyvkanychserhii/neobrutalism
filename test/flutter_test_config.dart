import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the bundled fonts so goldens show real glyphs, not test boxes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final name in ['Oswald', 'Manrope', 'MaterialSymbolsSharp']) {
    final bytes = File('assets/fonts/$name.ttf').readAsBytesSync();
    await (FontLoader(
      'packages/neobrutalism/$name',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
  await testMain();
}

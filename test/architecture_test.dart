import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layers in dependency order: a layer may import only itself and the
/// layers before it. `material/` is the optional bridge and sits on top.
const _layers = [
  'foundation',
  'theme',
  'primitives',
  'components',
  'overlays',
  'material',
];

final _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

Iterable<File> _dartFiles(String dir) => Directory(dir).existsSync()
    ? Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
    : const [];

Iterable<String> _imports(File file) => file
    .readAsLinesSync()
    .map(_import.firstMatch)
    .whereType<RegExpMatch>()
    .map((m) => m.group(1)!);

String? _layerOf(String path) {
  final match = RegExp('(?:^|/)src/([^/]+)/').firstMatch(path);
  return match?.group(1);
}

void main() {
  test('only src/material/ may import Material or Cupertino', () {
    final offenders = [
      for (final file in _dartFiles('lib'))
        if (_layerOf(file.path) != 'material')
          for (final uri in _imports(file))
            if (uri == 'package:flutter/material.dart' ||
                uri == 'package:flutter/cupertino.dart')
              '${file.path} -> $uri',
    ];
    expect(offenders, isEmpty);
  });

  test('layers import only themselves and lower layers', () {
    final offenders = <String>[];
    for (final file in _dartFiles('lib/src')) {
      final from = _layerOf(file.path)!;
      expect(_layers, contains(from), reason: 'unknown layer: ${file.path}');
      for (final uri in _imports(file)) {
        final to = _layerOf(uri);
        if (to == null) continue;
        if (_layers.indexOf(to) > _layers.indexOf(from)) {
          offenders.add('${file.path} -> $uri');
        }
      }
    }
    expect(offenders, isEmpty);
  });
}

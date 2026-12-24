@Tags(['golden'])
library;

// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/material.dart';
import 'package:neobrutalism/neobrutalism.dart';

void main() {
  for (final (name, theme) in [
    ('light', NeoThemeData.light()),
    ('dark', NeoThemeData.dark()),
  ]) {
    testWidgets('material $name', (tester) async {
      tester.view
        ..physicalSize = const Size(420, 860)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme.toMaterialTheme(),
          builder: NeoMaterialBridge.builder,
          home: Scaffold(
            appBar: AppBar(title: const Text('MATERIAL')),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {},
              icon: const Icon(NeoIcons.add),
              label: const Text('NEW'),
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(onPressed: () {}, child: const Text('FILLED')),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('ELEVATED'),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('OUTLINED'),
                    ),
                    TextButton(onPressed: () {}, child: const Text('TEXT')),
                    const FilledButton(onPressed: null, child: Text('OFF')),
                    NeoButton(label: 'Neo', onPressed: () {}),
                  ],
                ),
                const SizedBox(height: 16),
                const Card(
                  child: ListTile(
                    leading: Icon(NeoIcons.menuBook),
                    title: Text('A card with a list tile'),
                    subtitle: Text('Material, in the kit\u2019s look'),
                  ),
                ),
                const SizedBox(height: 16),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Name',
                    hintText: 'Ada',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(value: true, onChanged: (_) {}),
                    Checkbox(value: false, onChanged: (_) {}),
                    Switch(value: true, onChanged: (_) {}),
                    Switch(value: false, onChanged: (_) {}),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Design'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    FilterChip(label: const Text('Code'), onSelected: (_) {}),
                  ],
                ),
                const SizedBox(height: 16),
                Slider(value: 0.4, onChanged: (_) {}),
                const LinearProgressIndicator(value: 0.6),
              ],
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/material_$name.png'),
      );
    });
  }
}

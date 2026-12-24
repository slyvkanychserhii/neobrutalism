// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'package:flutter/material.dart';
import 'package:neobrutalism/material.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// Material widgets under `toMaterialTheme()`, beside the kit's. The rest
/// of the gallery is a plain `WidgetsApp`, so this page brings its own
/// Material theme and localizations.
class MaterialBridgePage extends StatelessWidget {
  const MaterialBridgePage({super.key});

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    delegates: const [DefaultMaterialLocalizations.delegate],
    child: Theme(
      data: context.neo.toMaterialTheme(),
      child: const Material(
        type: MaterialType.transparency,
        child: _Showcase(),
      ),
    ),
  );
}

class _Showcase extends StatefulWidget {
  const _Showcase();

  @override
  State<_Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<_Showcase> {
  int _taps = 0;
  bool _check = true;
  bool _switch = false;
  double _volume = 0.4;
  final _tags = <String>{'Design'};
  DateTime? _date;
  String _answer = 'none';

  Future<void> _ask() async {
    final page = context;
    final answer = await showDialog<String>(
      context: page,
      // The dialog's route is under the app's navigator, above this page's
      // localizations.
      builder: (context) => Localizations.override(
        context: page,
        delegates: const [DefaultMaterialLocalizations.delegate],
        child: AlertDialog(
          title: const Text('DELETE THE FILE?'),
          content: const Text('It cannot be brought back.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'Kept'),
              child: const Text('KEEP'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, 'Deleted'),
              child: const Text('DELETE'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() => _answer = answer ?? 'none');
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Material buttons',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: s.sm,
                runSpacing: s.sm,
                children: [
                  FilledButton(
                    onPressed: () => setState(() => _taps++),
                    child: const Text('FILLED'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _taps++),
                    child: const Text('ELEVATED'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _taps++),
                    child: const Text('OUTLINED'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _taps++),
                    child: const Text('TEXT'),
                  ),
                  const FilledButton(onPressed: null, child: Text('OFF')),
                  NeoButton(
                    label: 'Neo beside',
                    onPressed: () => setState(() => _taps++),
                  ),
                ],
              ),
              SizedBox(height: s.xs),
              Text('Taps: $_taps', style: caption),
            ],
          ),
        ),
        GallerySection(
          'Material content',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Card(
                  child: ListTile(
                    leading: Icon(NeoIcons.menuBook),
                    title: Text('A card with a list tile'),
                    subtitle: Text('Bordered, with a hard shadow'),
                  ),
                ),
                SizedBox(height: s.md),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Name',
                    hintText: 'Ada',
                    helperText: 'A Material text field',
                  ),
                ),
                SizedBox(height: s.md),
                Row(
                  children: [
                    Checkbox(
                      value: _check,
                      onChanged: (v) => setState(() => _check = v ?? false),
                    ),
                    const Text('Checkbox'),
                    SizedBox(width: s.md),
                    Switch(
                      value: _switch,
                      onChanged: (v) => setState(() => _switch = v),
                    ),
                    const Text('Switch'),
                  ],
                ),
                Wrap(
                  spacing: s.xs,
                  children: [
                    for (final tag in ['Design', 'Code', 'Music'])
                      FilterChip(
                        label: Text(tag),
                        selected: _tags.contains(tag),
                        onSelected: (on) => setState(
                          () => on ? _tags.add(tag) : _tags.remove(tag),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: s.md),
                Slider(
                  value: _volume,
                  onChanged: (v) => setState(() => _volume = v),
                ),
                LinearProgressIndicator(value: _volume),
              ],
            ),
          ),
        ),
        GallerySection(
          'Material dialog',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton(onPressed: _ask, child: const Text('ASK')),
              SizedBox(height: s.xs),
              Text('Answer: $_answer', style: caption),
            ],
          ),
        ),
        GallerySection(
          'Calendar in Material\u2019s words',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: NeoDateField(
              label: 'Date',
              value: _date,
              labels: NeoMaterialCalendarLabels.of(context),
              onChanged: (d) => setState(() => _date = d),
            ),
          ),
        ),
      ],
    );
  }
}

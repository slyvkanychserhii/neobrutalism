import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/demo_button.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoSurface and NeoInteraction.
class PrimitivesPage extends StatefulWidget {
  const PrimitivesPage({super.key});

  @override
  State<PrimitivesPage> createState() => _PrimitivesPageState();
}

class _PrimitivesPageState extends State<PrimitivesPage> {
  int _taps = 0;
  int _longPresses = 0;
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(color: c.onSurfaceMuted);
    void tap() => setState(() => _taps++);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'NeoInteraction',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tap, hold, hover, or focus with Tab and press Enter or '
                'Space. Taps: $_taps · long presses: $_longPresses',
                style: caption,
              ),
              SizedBox(height: s.md),
              Wrap(
                spacing: s.lg,
                runSpacing: s.lg,
                children: [
                  DemoButton(label: 'Surface', onPressed: tap),
                  DemoButton(
                    label: 'Primary',
                    color: c.primary,
                    foregroundColor: c.onPrimary,
                    onPressed: tap,
                  ),
                  DemoButton(
                    label: 'Accent',
                    color: c.accent,
                    foregroundColor: c.onAccent,
                    onPressed: tap,
                  ),
                  DemoButton(label: 'Rounded', radius: 12, onPressed: tap),
                  DemoButton(
                    label: 'Long press me',
                    onPressed: tap,
                    onLongPress: () => setState(() => _longPresses++),
                  ),
                  DemoButton(
                    label: _selected ? 'Selected' : 'Select',
                    selected: _selected,
                    onPressed: () => setState(() => _selected = !_selected),
                  ),
                  const DemoButton(label: 'Disabled', onPressed: null),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          'NeoSurface',
          child: Wrap(
            spacing: s.lg,
            runSpacing: s.lg,
            children: [
              for (final (label, color, radius, shadow, focused)
                  in <(String, Color?, double?, Offset?, bool)>[
                    ('default', null, null, null, false),
                    ('radius 16', null, 16, null, false),
                    ('shadow −6, 6', null, null, const Offset(-6, 6), false),
                    ('no shadow', null, null, Offset.zero, false),
                    (
                      'translucent',
                      c.primary.withValues(alpha: 0.3),
                      null,
                      null,
                      false,
                    ),
                    ('focused', null, null, null, true),
                  ])
                SizedBox(
                  width: 150,
                  height: 80,
                  child: NeoSurface(
                    color: color,
                    radius: radius,
                    shadowOffset: shadow,
                    focused: focused,
                    foregroundColor: c.onSurface,
                    padding: EdgeInsets.all(s.xs),
                    child: Text(label, style: neo.typography.label),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

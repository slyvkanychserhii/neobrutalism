import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/gallery_icons.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoCard, NeoChip, NeoBadge and NeoDivider.
class ContentPage extends StatefulWidget {
  const ContentPage({super.key});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  int _cardTaps = 0;
  int _count = 3;
  final _filters = <String>{'Design'};
  final _cities = ['Kyiv', 'Lviv', 'Odesa', 'Kharkiv'];

  static const _allFilters = ['Design', 'Code', 'Music', 'Sport', 'Travel'];

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final c = neo.colors;
    final caption = neo.typography.caption.copyWith(color: c.onSurfaceMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Cards',
          child: Wrap(
            spacing: s.md,
            runSpacing: s.md,
            children: [
              SizedBox(
                width: 260,
                child: NeoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PLAIN', style: neo.typography.title),
                      SizedBox(height: s.xs),
                      const Text(
                        'A surface for content. It does not react to input.',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 260,
                child: NeoCard(
                  onPressed: () => setState(() => _cardTaps++),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INTERACTIVE', style: neo.typography.title),
                      SizedBox(height: s.xs),
                      Text('The whole card is a button. Taps: $_cardTaps'),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 260,
                child: NeoCard(
                  style: NeoCardStyle(
                    backgroundColor: WidgetStatePropertyAll(c.accent),
                    foregroundColor: WidgetStatePropertyAll(c.onAccent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('STYLED', style: neo.typography.title),
                          SizedBox(width: s.xs),
                          const NeoBadge(label: 'New'),
                        ],
                      ),
                      SizedBox(height: s.xs),
                      const Text('Colors come from a NeoCardStyle.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          'Chips',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filters: ${_filters.join(', ')}', style: caption),
              SizedBox(height: s.sm),
              Wrap(
                spacing: s.sm,
                runSpacing: s.sm,
                children: [
                  for (final filter in _allFilters)
                    NeoChip(
                      label: filter,
                      selected: _filters.contains(filter),
                      onSelected: (on) => setState(
                        () =>
                            on ? _filters.add(filter) : _filters.remove(filter),
                      ),
                    ),
                  const NeoChip(label: 'Disabled'),
                ],
              ),
              SizedBox(height: s.lg),
              Text('Tap a cross to remove a city.', style: caption),
              SizedBox(height: s.sm),
              Wrap(
                spacing: s.sm,
                runSpacing: s.sm,
                children: [
                  for (final city in _cities)
                    NeoChip(
                      label: city,
                      icon: const Icon(GalleryIcons.star),
                      onDeleted: () => setState(() => _cities.remove(city)),
                      deleteLabel: 'Remove $city',
                    ),
                  if (_cities.isEmpty)
                    NeoButton.secondary(
                      label: 'Bring them back',
                      size: NeoButtonSize.small,
                      onPressed: () => setState(
                        () => _cities.addAll([
                          'Kyiv',
                          'Lviv',
                          'Odesa',
                          'Kharkiv',
                        ]),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          'Badges',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: s.sm,
                runSpacing: s.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: const [
                  NeoBadge(label: 'New'),
                  NeoBadge.secondary(label: 'Draft'),
                  NeoBadge.accent(label: 'Pro', icon: Icon(GalleryIcons.star)),
                  NeoBadge.danger(label: 'Error'),
                  NeoBadge.danger(count: 7),
                  NeoBadge.danger(count: 120),
                  NeoBadge.danger(),
                ],
              ),
              SizedBox(height: s.lg),
              Row(
                children: [
                  NeoBadge.danger(
                    count: _count,
                    semanticLabel: '$_count notifications',
                    child: NeoIconButton(
                      icon: const Icon(GalleryIcons.settings),
                      semanticLabel: 'Notifications',
                      onPressed: () => setState(() => _count = 0),
                    ),
                  ),
                  SizedBox(width: s.lg),
                  NeoButton.secondary(
                    label: '+1',
                    size: NeoButtonSize.small,
                    onPressed: () => setState(() => _count++),
                  ),
                  SizedBox(width: s.sm),
                  Text('Tap the bell to clear', style: caption),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          'Dividers',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Above the line'),
              const NeoDivider(),
              const Text('Below the line'),
              SizedBox(height: s.md),
              const NeoDivider(label: 'or'),
              SizedBox(height: s.md),
              const SizedBox(
                height: 32,
                child: Row(
                  children: [
                    Text('Left'),
                    NeoDivider.vertical(),
                    Text('Middle'),
                    NeoDivider.vertical(),
                    Text('Right'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

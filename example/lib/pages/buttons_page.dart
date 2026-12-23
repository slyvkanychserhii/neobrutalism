import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/gallery_icons.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoButton, NeoIconButton and NeoLinkButton.
class ButtonsPage extends StatefulWidget {
  const ButtonsPage({super.key});

  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  String _last = '—';

  VoidCallback _tap(String name) =>
      () => setState(() => _last = name);

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );

    // Shadows are part of a button's size, so the gaps are measured from
    // the shadow's edge.
    Widget wrap(List<Widget> children) => Wrap(
      spacing: s.md,
      runSpacing: s.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Last pressed: $_last', style: caption),
        SizedBox(height: s.lg),
        GallerySection(
          'Variants',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              wrap([
                NeoButton(label: 'Primary', onPressed: _tap('Primary')),
                NeoButton.secondary(
                  label: 'Secondary',
                  onPressed: _tap('Secondary'),
                ),
                NeoButton.accent(label: 'Accent', onPressed: _tap('Accent')),
                NeoButton.danger(label: 'Danger', onPressed: _tap('Danger')),
              ]),
              SizedBox(height: s.md),
              wrap(const [
                NeoButton(label: 'Primary', onPressed: null),
                NeoButton.secondary(label: 'Secondary', onPressed: null),
                NeoButton.accent(label: 'Accent', onPressed: null),
                NeoButton.danger(label: 'Danger', onPressed: null),
              ]),
            ],
          ),
        ),
        GallerySection(
          'Sizes and icons',
          child: wrap([
            NeoButton(
              label: 'Small',
              size: NeoButtonSize.small,
              icon: const Icon(GalleryIcons.add),
              onPressed: _tap('Small'),
            ),
            NeoButton(
              label: 'Medium',
              icon: const Icon(GalleryIcons.download),
              onPressed: _tap('Medium'),
            ),
            NeoButton.accent(
              label: 'Large',
              size: NeoButtonSize.large,
              trailingIcon: const Icon(GalleryIcons.arrowForward),
              onPressed: _tap('Large'),
            ),
          ]),
        ),
        GallerySection(
          'Icon buttons',
          child: wrap([
            NeoIconButton(
              icon: const Icon(GalleryIcons.search),
              semanticLabel: 'Search',
              onPressed: _tap('Search'),
            ),
            NeoIconButton.primary(
              icon: const Icon(GalleryIcons.add),
              semanticLabel: 'Add',
              onPressed: _tap('Add'),
            ),
            NeoIconButton.accent(
              icon: const Icon(GalleryIcons.star),
              semanticLabel: 'Star',
              size: NeoButtonSize.medium,
              onPressed: _tap('Star'),
            ),
            NeoIconButton.danger(
              icon: const Icon(GalleryIcons.delete),
              semanticLabel: 'Delete',
              size: NeoButtonSize.large,
              onPressed: _tap('Delete'),
            ),
            const NeoIconButton(
              icon: Icon(GalleryIcons.settings),
              semanticLabel: 'Settings',
              onPressed: null,
            ),
          ]),
        ),
        GallerySection(
          'Links',
          child: wrap([
            NeoLinkButton(label: 'See all', onPressed: _tap('See all')),
            NeoLinkButton(
              label: 'Next',
              trailingIcon: const Icon(GalleryIcons.arrowForward),
              onPressed: _tap('Next'),
            ),
            const NeoLinkButton(label: 'Disabled', onPressed: null),
          ]),
        ),
        GallerySection(
          'Full width',
          child: SizedBox(
            width: double.infinity,
            child: NeoButton(
              label: 'Continue',
              trailingIcon: const Icon(GalleryIcons.arrowForward),
              onPressed: _tap('Continue'),
            ),
          ),
        ),
        GallerySection(
          'Custom style',
          child: wrap([
            NeoButton(
              label: 'Pink',
              style: NeoButtonStyle.from(
                backgroundColor: const Color(0xFFFF6FB5),
                foregroundColor: const Color(0xFF111111),
              ),
              onPressed: _tap('Pink'),
            ),
            NeoButton.secondary(
              label: 'Sentence case',
              style: const NeoButtonStyle(uppercase: false),
              onPressed: _tap('Sentence case'),
            ),
            // A subtree with its own button theme.
            NeoButtonTheme(
              data: const NeoButtonThemeData(style: NeoButtonStyle(radius: 16)),
              child: Wrap(
                spacing: s.md,
                children: [
                  NeoButton(label: 'Rounded', onPressed: _tap('Rounded')),
                  NeoIconButton.accent(
                    icon: const Icon(GalleryIcons.favorite),
                    semanticLabel: 'Like',
                    onPressed: _tap('Like'),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

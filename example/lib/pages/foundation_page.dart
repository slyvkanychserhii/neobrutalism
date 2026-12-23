import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// Shows the theme: colors, typography, spacing and metrics.
class FoundationPage extends StatelessWidget {
  const FoundationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection('Palette', child: _Palette()),
        GallerySection('Typography', child: _Typography()),
        GallerySection('Spacing', child: _Spacing()),
        GallerySection('Metrics', child: _Metrics()),
      ],
    );
  }
}

/// The seven colors of the classic palette, with what they are for. The
/// themes mix the shades they need from these.
class _Palette extends StatelessWidget {
  const _Palette();

  @override
  Widget build(BuildContext context) {
    const p = NeoPalette.classic;
    final colors = <(String, String, Color)>[
      ('Ink', 'Text, borders', p.ink),
      ('Paper', 'Background', p.paper),
      ('White', 'Surfaces', p.white),
      ('Blue', 'Actions', p.primary),
      ('Lime', 'Accent, success', p.accent),
      ('Yellow', 'Warnings', p.warning),
      ('Red', 'Danger', p.danger),
    ];
    final neo = context.neo;
    final s = neo.spacing;
    final c = neo.colors;
    String hex(Color color) {
      final rgb = color.toARGB32() & 0xFFFFFF;
      return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
    }

    Widget line(String text, TextStyle style) =>
        Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);

    // An even grid: two columns on a phone, more where they fit at 150 or
    // wider, every card the same size.
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = s.xs;
        final width = constraints.maxWidth;
        final columns = ((width + gap) / (150 + gap)).floor().clamp(2, 6);
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (name, role, color) in colors)
              SizedBox(
                width: cardWidth,
                child: NeoSurface(
                  color: c.surface,
                  shadowOffset: Offset.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 48, child: ColoredBox(color: color)),
                      SizedBox(
                        height: neo.metrics.borderWidth,
                        child: ColoredBox(color: c.border),
                      ),
                      Padding(
                        padding: EdgeInsets.all(s.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            line(
                              name.toUpperCase(),
                              neo.typography.button.copyWith(
                                color: c.onSurface,
                              ),
                            ),
                            line(
                              hex(color),
                              neo.typography.caption.copyWith(
                                color: c.onSurface,
                              ),
                            ),
                            line(
                              role,
                              neo.typography.caption.copyWith(
                                color: c.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Typography extends StatelessWidget {
  const _Typography();

  @override
  Widget build(BuildContext context) {
    final t = context.neo.typography;
    final styles = <(String, TextStyle)>[
      ('display', t.display),
      ('headline', t.headline),
      ('title', t.title),
      ('body', t.body),
      ('bodyStrong', t.bodyStrong),
      ('label', t.label),
      ('caption', t.caption),
      ('button', t.button),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, style) in styles)
          Padding(
            padding: EdgeInsets.only(bottom: context.neo.spacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: t.caption.copyWith(
                    color: context.neo.colors.onSurfaceMuted,
                  ),
                ),
                Text('Bold type · Жирный шрифт 123', style: style),
              ],
            ),
          ),
      ],
    );
  }
}

class _Spacing extends StatelessWidget {
  const _Spacing();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final steps = <(String, double)>[
      ('xxs', s.xxs),
      ('xs', s.xs),
      ('sm', s.sm),
      ('md', s.md),
      ('lg', s.lg),
      ('xl', s.xl),
      ('xxl', s.xxl),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, value) in steps)
          Padding(
            padding: EdgeInsets.only(bottom: s.xs),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(name, style: neo.typography.label),
                ),
                Container(width: value, height: 16, color: neo.colors.primary),
                SizedBox(width: s.xs),
                Text('${value.round()}', style: neo.typography.caption),
              ],
            ),
          ),
      ],
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final m = neo.metrics;
    return Align(
      alignment: Alignment.centerLeft,
      child: NeoSurface(
        padding: EdgeInsets.all(neo.spacing.md),
        child: Text(
          'border ${m.borderWidth} · radius ${m.radius}\n'
          'shadow ${m.shadowOffset.dx}, ${m.shadowOffset.dy} · '
          'tap ${m.minTapTarget}',
          style: neo.typography.bodyStrong.copyWith(
            color: neo.colors.onSurface,
          ),
        ),
      ),
    );
  }
}

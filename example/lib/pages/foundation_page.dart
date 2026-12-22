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
        GallerySection('Colors', child: _Colors()),
        GallerySection('Typography', child: _Typography()),
        GallerySection('Spacing', child: _Spacing()),
        GallerySection('Metrics', child: _Metrics()),
      ],
    );
  }
}

class _Colors extends StatelessWidget {
  const _Colors();

  @override
  Widget build(BuildContext context) {
    final c = context.neo.colors;
    final pairs = <(String, Color, Color)>[
      ('background', c.background, c.onBackground),
      ('surface', c.surface, c.onSurface),
      ('surfaceMuted', c.surfaceMuted, c.onSurfaceMuted),
      ('primary', c.primary, c.onPrimary),
      ('accent', c.accent, c.onAccent),
      ('danger', c.danger, c.onDanger),
      ('success', c.success, c.onSuccess),
      ('warning', c.warning, c.onWarning),
      ('inverse', c.inverse, c.onInverse),
      ('disabled', c.disabled, c.onDisabled),
    ];
    final s = context.neo.spacing;
    return Wrap(
      spacing: s.md,
      runSpacing: s.md,
      children: [
        for (final (name, bg, fg) in pairs)
          SizedBox(
            width: 150,
            height: 72,
            child: NeoSurface(
              color: bg,
              padding: EdgeInsets.all(s.xs),
              child: Text(
                name,
                style: context.neo.typography.label.copyWith(color: fg),
              ),
            ),
          ),
      ],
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

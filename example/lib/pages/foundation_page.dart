import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// Shows the theme: colors, typography, spacing and metrics.
class FoundationPage extends StatelessWidget {
  const FoundationPage({
    required this.dark,
    required this.onToggleDark,
    super.key,
  });

  final bool dark;
  final VoidCallback onToggleDark;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final c = neo.colors;
    final s = neo.spacing;
    return ColoredBox(
      color: c.background,
      child: DefaultTextStyle(
        style: neo.typography.body.copyWith(color: c.onBackground),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(s.screen),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('NEOBRUTALISM', style: neo.typography.display),
                  ),
                  _Toggle(dark: dark, onTap: onToggleDark),
                ],
              ),
              SizedBox(height: s.xl),
              const _Section('Colors', child: _Colors()),
              const _Section('Typography', child: _Typography()),
              const _Section('Spacing', child: _Spacing()),
              const _Section('Metrics', child: _Metrics()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, {required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Padding(
      padding: EdgeInsets.only(bottom: neo.spacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title.toUpperCase(), style: neo.typography.headline),
          SizedBox(height: neo.spacing.md),
          child,
        ],
      ),
    );
  }
}

/// Plain bordered box with a hard shadow, until NeoSurface exists.
class _Box extends StatelessWidget {
  const _Box({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final m = neo.metrics;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? neo.colors.surface,
        border: Border.all(color: neo.colors.border, width: m.borderWidth),
        borderRadius: BorderRadius.circular(m.radius),
        boxShadow: [
          BoxShadow(color: neo.colors.shadow, offset: m.shadowOffset),
        ],
      ),
      child: child,
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.dark, required this.onTap});

  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Semantics(
      button: true,
      label: 'Toggle dark theme',
      child: GestureDetector(
        onTap: onTap,
        child: _Box(
          color: neo.colors.accent,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: neo.spacing.md,
              vertical: neo.spacing.sm,
            ),
            child: Text(
              dark ? 'LIGHT' : 'DARK',
              style: neo.typography.button.copyWith(color: neo.colors.onAccent),
            ),
          ),
        ),
      ),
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
            child: _Box(
              color: bg,
              child: Padding(
                padding: EdgeInsets.all(s.xs),
                child: Text(
                  name,
                  style: context.neo.typography.label.copyWith(color: fg),
                ),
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
      child: _Box(
        child: Padding(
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
      ),
    );
  }
}

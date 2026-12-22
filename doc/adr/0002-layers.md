# 0002. Layered package structure

**Status:** Accepted · 2026-12-22

## Decision

```
lib/neobrutalism.dart   the only public entry point
lib/src/
  foundation/   plain data: palette, metrics, typography, motion
  theme/        NeoTheme (InheritedTheme), NeoThemeData, component themes
  primitives/   NeoSurface, NeoInteraction, focus ring, text, icon
  components/   one folder per component: <name>.dart, _style.dart, _theme.dart
  overlays/     dialog, sheet, toast, menu, tooltip
  material/     optional Material bridge
```

A layer imports only itself and the layers above it in this list.
One public widget per file; private helpers may share its file.
The example gallery lives in `example/` and is never part of `lib/`.

## Why

The previous kit grouped unrelated widgets in files such as
`neo_controls.dart` and `neo_misc.dart`, and shipped its gallery inside
`lib/`. Clear layers keep dependencies one-directional, make each component
easy to find and test, and keep the published package small.

## Consequences

Enforced by `test/architecture_test.dart`.

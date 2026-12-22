# 0003. Theme model

**Status:** Accepted · 2026-12-22

## Context

In `neo_ui` spacing, stroke and shadow sizes were `static const` and could
not be themed; `NeoTheme.copyWith` covered 7 of 22 fields; the theme was a
Material `ThemeExtension`.

## Decision

- `NeoTheme` is an `InheritedTheme` holding an immutable `NeoThemeData`.
  `NeoTheme.of(context)` falls back to the default light theme when no
  ancestor exists, so components never crash without setup.
- `NeoThemeData` is composed of:
  - `NeoColors` – semantic roles (`background`, `surface`, `onSurface`,
    `primary`, `onPrimary`, `border`, `shadow`, …), built for light and
    dark from a `NeoPalette` of raw brand colors;
  - `NeoMetrics` – border width, shadow offset, corner radius (default 0),
    spacing scale, minimum tap target;
  - `NeoTypography` – text styles on the bundled fonts;
  - `NeoMotion` – durations and curves;
  - component themes (`NeoButtonThemeData`, …).
- Every theme class is `@immutable` and implements a complete `copyWith`,
  a static `lerp`, `==` and `hashCode`. `updateShouldNotify` compares by
  value, so rebuilding an app with an equal theme rebuilds nothing below.
- Every field of every theme class is covered by tests of `copyWith`,
  `lerp` and equality.

## Consequences

Density, rounded corners and shadow size are one theme change away.
`AnimatedNeoTheme` can interpolate between light and dark.

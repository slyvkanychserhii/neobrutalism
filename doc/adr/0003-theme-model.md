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

## Implementation notes (step 1)

- Spacing became its own class, `NeoSpacing` (with `scale(factor)`), so
  `NeoThemeData` has five parts: `colors`, `metrics`, `spacing`,
  `typography`, `motion`. Component themes are added with their components.
- `NeoThemeData(...)`, `.light(...)`, `.dark(...)` are convenience
  factories; `NeoThemeData.raw` takes every part explicitly.
- Shadow offsets are `Offset`s, so a shadow can point in any direction;
  `NeoMetrics.shadowInsets` gives the room a clipping parent must leave.
- Text styles carry no color. The bundled fonts are variable, so styles set
  `fontVariations` to the weight as well as `fontWeight`.
- In the dark scheme the focus color is the accent: the default primary
  blue reaches only 3.2:1 on the near-black background.
- `test/helpers/value_class.dart` checks every field of a theme class in
  `copyWith`, `lerp`, `==` and `hashCode`; contrast pairs are tested too.

# 0013. The Material bridge is a library of its own

**Status:** Accepted · 2026-12-24

## Context

The core needs only `package:flutter/widgets.dart` (ADR 0001), yet most
apps are `MaterialApp`s and keep some Material widgets: a date picker, a
`TextField` in a form, a `SnackBar`. Beside the kit's widgets those look
like another app, and the kit's theme does not reach them. ADR 0002 left
a `material/` layer on top for this.

## Decision

- `lib/src/material/` may import `package:flutter/material.dart`; it is
  exported by `package:neobrutalism/material.dart`, not by
  `neobrutalism.dart`, so an app that does not import it does not pull
  Material in through the kit.
- `NeoThemeData.toMaterialTheme()` builds a `ThemeData` from the kit's
  theme: the color roles as the color scheme, the kit's type as the text
  theme, and component themes for the buttons, FAB, card, fields,
  dialog, sheet, app bar, toggles, chips, list tile, progress, slider,
  snack bar, tooltip, navigation bar, tabs, menus and pickers: thick
  borders, hard shadows, no elevation and no ripples.
- The shadows come from `NeoMaterialBorder`, an `OutlinedBorder` that
  paints the border inside its rectangle and the shadow outside it, only
  where the box does not cover it. Material paints a shape's border over
  the content and does not clip it, so no widget needs to change. As a
  button's `shape` is a state property, the shadow grows on hover and
  goes on press or when the button is off.
- The `ThemeData` carries the kit's theme in a `ThemeExtension`, and
  `NeoMaterialBridge` (for `MaterialApp.builder`) puts it under the app
  as a `NeoTheme`. Light and dark themes, `themeMode` and the theme's
  animation then drive both kits together; the extension lerps with
  `NeoThemeData.lerp`.
- `NeoMaterialCalendarLabels` takes the calendar's words from
  `MaterialLocalizations`: month and dates as Material formats them, the
  narrow weekday names and the first day of the week.

## Consequences

- Material widgets keep their own behavior and metrics: a pressed button
  loses its shadow instead of moving into it, and the shadow is outside
  the widget's size, unlike the kit's (ADR 0008), so it needs a margin,
  which the card theme gives.
- The kit's components never depend on the bridge; it can lag behind
  them without breaking them.
- The time picker's labels stay the kit's: Material has no names for
  seconds or for the units of a duration.
- Flutter 3.50 deprecates `package:flutter/material.dart` for the
  `material_ui` package. The bridge keeps the old library, ignoring the
  deprecation in its files, while the package supports Flutter 3.35: a
  dependency on `material_ui` would raise that floor for the whole
  package. `unnecessary_ignore` is off, as the SDKs before 3.50 do not
  report what is ignored. Moving to `material_ui`, or the bridge to a
  package of its own, is for when the floor moves up.

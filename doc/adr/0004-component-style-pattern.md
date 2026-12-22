# 0004. Style + Theme + Widget per component

**Status:** Accepted · 2026-12-22

## Context

`neo_ui` expressed variants as an `enum` with a `switch` in each widget.
Users could not add their own variant, and state handling (hover, focus,
pressed, disabled) was spread across widgets.

## Decision

Each component has three parts, modelled on Flutter's `ButtonStyle`:

- **Style** (`NeoButtonStyle`): every visual property as a nullable value
  or a `WidgetStateProperty`, with `copyWith`, `merge`, `lerp`, `==`.
- **Theme** (`NeoButtonThemeData` in `NeoThemeData`, optionally overridden
  in a subtree by a `NeoButtonTheme` widget).
- **Widget** (`NeoButton`) taking an optional `style`.

Values resolve in this order: `style` argument → nearest component theme →
defaults derived from `NeoColors` / `NeoMetrics`.

Built-in variants are named constructors or static style factories
(`NeoButton.primary`, `NeoButtonStyle.accent(...)`), not enums.

All interactive components share one primitive, `NeoInteraction`, which
owns the `WidgetStatesController`, gestures, keyboard actions, focus,
mouse cursor, haptics, minimum press visibility and semantics.

## Consequences

Custom variants need no fork. Behaviour fixes in `NeoInteraction` reach
every interactive component at once.

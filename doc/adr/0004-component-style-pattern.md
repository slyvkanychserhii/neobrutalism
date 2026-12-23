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

## Implementation notes (step 3, buttons)

- **Where files live.** A component's style and theme data are part of
  `NeoThemeData`, so they belong to the theme layer:
  `lib/src/theme/button/neo_button_style.dart` and `neo_button_theme.dart`
  (`NeoButtonThemeData` and the `NeoButtonTheme` subtree override). The
  widgets live in `lib/src/components/button/`. This keeps the layer rule
  of ADR 0002; the `components/<name>/_style.dart` sketch above is
  superseded.
- **Resolution is per state.** `NeoButtonLayers` walks the sources
  (widget style → variant theme → theme style → defaults) for every
  property and every state set, taking the first non-null value. A style
  that only knows its enabled color, such as `NeoButtonStyle.from(...)`,
  keeps the default disabled look.
- **Variants** are named constructors (`NeoButton.secondary`, ...), backed
  by an internal enum; each has its own slot in `NeoButtonThemeData`.
  `NeoIconButton` adds an `icon` slot before its variant;
  `NeoLinkButton` uses only the `link` slot, since general button colors
  make no sense for a link.
- **`lerp` and null.** In a style, null means "use the next source", not
  zero. Where only one side sets a property (or a state), `lerp` switches
  at the midpoint instead of fading to 0 or transparent; otherwise an
  animated theme change would end with, e.g., radius 0.
- **Labels** are one `Text.rich` with icons as `WidgetSpan`s: it wraps and
  centers in any constraints. A `Row` with `Flexible` asserts inside
  another `Row`.
- **Minimum size** comes from an outer `ConstrainedBox`; an
  `Align(widthFactor: 1, heightFactor: 1)` inside centers the content in
  it without `IntrinsicHeight`. Nothing is ever smaller than
  `NeoMetrics.minTapTarget`; a link draws small but its tap area is not.
- **Icon-only semantics.** `NeoInteraction.excludeSemantics` excludes only
  the content: excluding at the outer `Semantics` also removed the focus
  semantics, so screen readers did not report icon buttons as focusable.
- **Press motion.** A press is instant, like a hard mechanical key, and
  follows the finger exactly: down at the touch, up at the release.
  There is no press animation at all: `NeoInteraction` has no animation
  controller, its builder gets only the states, and `NeoSurface` takes a
  `pressed` flag. Pressed, the box moves half its shadow offset
  (`NeoMetrics.pressDepth`) and the shadow disappears: one frame that reads
  as a click, where neobrutalism.dev animates the same move over 150 ms. The only exception is a press that no frame has shown
  yet when it is released — a quick tap in a scroll view delivers down
  and up together, and so do Enter and Space; it stays down for
  `NeoMotion.pressHold` (80 ms) so it is seen. Material shows such taps
  by letting its ripple play out, Cupertino by finishing its fade; an
  instant switch has nothing to play out, so it needs the hold. A
  cancelled gesture (pointer moved away, lost to a scroll) rises at once.
  Tried and rejected: a 90 ms travel held 140 ms from the touch (rapid
  taps stuck), animated travel rising the moment the finger lifts (quick
  taps went halfway and twitched), full travel with a 40 ms pause (felt
  soft), and an instant switch held 80 ms from every touch (lagged behind
  the finger). An opt-in animated mode was kept for a while and then
  removed as not worth its extra branches.

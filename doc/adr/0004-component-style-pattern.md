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

## Implementation notes (step 4, card, chip, badge, divider)

- **One style per component in the theme.** `NeoThemeData` holds
  `card`, `chip`, `badge` and `divider` styles directly. There are no
  per-component subtree widgets like `NeoButtonTheme`; a subtree is
  restyled with `NeoTheme(data: theme.copyWith(chip: ...))`. Badge
  variants share the one theme style: per-variant colors come from the
  defaults and the widget's `style`.
- **Shared support** (`theme/style_support.dart`, not exported): null-aware
  `lerp` helpers, `EnabledOnly`/`EnabledOr` state properties and
  `NeoStyleLayers`, which walks widget style → theme → defaults per
  property and per state. The style classes themselves are plain value
  classes with the same contract as `NeoButtonStyle`.
- **Interactivity is opt-in where it is optional.** A `NeoCard` without
  callbacks is a plain surface: no `NeoInteraction`, no button semantics,
  no states. A `NeoChip` toggles through `onSelected`; one with only
  `onDeleted` is not shown disabled, and only a selectable chip reports a
  selected state to screen readers.
- **Selection is not color alone.** A selected chip is inverted and its
  leading icon becomes a check mark.
- **Glyphs instead of an icon font.** The core cannot rely on
  `MaterialIcons`, so the check mark and the delete cross are painted
  (`NeoGlyph`), with square line ends and a stroke of 1/7 of their size.
- **Labels keep inner semantics.** `NeoButtonLabel` puts the screen reader
  text on its `TextSpan`, not on the whole `Text`: a `semanticsLabel` on
  `Text` drops the semantics of every widget inside it, which hid a
  chip's delete button. (`toPlainText()` of such a span returns the read
  text, so tests find drawn text by `includeSemanticsLabels: false`.)
- **The delete zone is beside the chip, not inside it.** A first version
  put a small cross inside the label; it was about 22 px, hard to hit,
  and a held cross pressed the chip too. Now a deletable chip is a
  `Stack` of the chip and, over its end, a separate `NeoInteraction`
  covering a square slot the height of the inside of the box plus the
  border and shadow on that side (about 42 × 44 px). Touches there never
  reach the chip. The slot, drawn inside the chip so it moves with a
  press, is set off by a line and inverts on hover and press. Label and
  slot are laid out by a small render object, since a `Row` with
  `Flexible` asserts in unbounded width.
- **Sizes.** A chip's box is `minTapTarget` minus its small shadow
  (40 px), so with the shadow it is exactly the tap target. Badges are at
  least 22 px, dots 12 px, and a badge on a `child` is centred on its
  top-end corner without changing the child's size.

## Implementation notes (step 5, toggles)

- **Controlled, like Flutter's own.** `NeoCheckbox`, `NeoRadio` and
  `NeoSwitch` never change their value; they call `onChanged` with the
  next one. `onChanged: null` disables them.
- **The value is a state.** "On" (checked, chosen, switched on) adds
  `WidgetState.selected` to the states the style is resolved for, so
  `WidgetStateProperty.fromMap` keys it like hover or press. A partly
  checked checkbox counts as on: it is filled, with a dash.
- **One frame for all three.** `NeoToggleFrame` holds the interaction,
  the screen reader role (`checked`, `mixed`, `toggled`,
  `inMutuallyExclusiveGroup`) and the layout. Alone, a control sits in a
  `minTapTarget` square; with a label the whole row is the control, and
  the label wraps. The row is a small render object, `NeoLeadingLayout`,
  for the same reason as the chip: it works in unbounded width.
- **"On" is the accent, as on a chip.** A checked box, a chosen radio
  and the thumb of a switch that is on are filled with
  `NeoColors.accent`, their marks in `onAccent`; a selected chip uses
  `inverse` / `onInverse`, which is the same pair in the dark theme and
  ink with an accent label in the light one. A first version filled them
  with `primary` and turned the switch thumb into the surface color,
  which is near black in the dark theme.
- **The switch thumb is a block.** A square as high as the track, with
  its border over the track's, and a cross (off) or a check mark (on) so
  the state reads without color. It jumps, with no slide animation, the
  same as presses (the press notes above). The track is `primary` when
  on.
- **One square for all three.** Checkbox, radio and the switch thumb are
  32 px, as high as the switch, and a mark keeps a border width from the
  inside of its square, so a checked box and an on thumb are the same
  green square with the same 20 px check mark.

# 0012. Dialogs and sheets are routes; toasts live in the root overlay

**Status:** Accepted · 2026-12-23

## Context

The overlays layer adds the parts that float over a page: a dialog, a
bottom sheet and a toast. Material builds them on its own routes
(`DialogRoute`, `ModalBottomSheetRoute`) and on `ScaffoldMessenger`,
which the kit cannot use without Material (ADR 0001). The widgets layer
has what they need: `RawDialogRoute` and `PopupRoute` (a modal route with
a barrier, focus kept inside, Escape through `DismissIntent`, focus given
back on close) and `Overlay`.

## Decision

- `showNeoDialog` pushes a `RawDialogRoute` with the theme's scrim as the
  barrier; `NeoDialog` is the box inside: icon, title, scrolling
  content, actions that wrap. It fades and grows in.
- `showNeoBottomSheet` pushes a `PopupRoute` of our own: the sheet slides
  up from the bottom, at most nine tenths of the screen high. As in
  neo_ui it is a flat panel on the bottom edge (on the keyboard when it
  is up), from side to side, with no shadow: the route lays it out wider
  and taller by its border width where it touches an edge, so only its
  top border shows, and its content pads the system's bottom padding it
  covers. A margin or a max width narrower than the screen in the style
  brings its other borders back. A drag follows the finger without
  a curve and closes the sheet past half its travel or on a fling;
  otherwise it springs back.
- `showNeoToast` inserts a `NeoToast` into the root `Overlay`, at the
  bottom, above the keyboard. One toast shows per overlay: a new one
  replaces it. It closes after its time, on its action or close button,
  on a swipe, or by its `NeoToastController`. The time stops while a
  pointer is over it, and, for a toast with an action, while a screen
  reader is on (so the action can be reached). It is a live region.
- Routes and toasts carry the caller's themes over
  (`InheritedTheme.capture`), so a page with its own `NeoTheme` shows
  them in its theme.
- Reduced motion (`MediaQuery.disableAnimations`) shows and hides them
  at once.
- Their looks are `NeoDialogStyle`, `NeoSheetStyle` and `NeoToastStyle`
  in `NeoThemeData`. Per ADR 0010 the colors they need arrive with them:
  `scrim` (the barrier), and `success` and `warning` with their `on`
  colors for the toast kinds, in `NeoColors` (with `warning` in
  `NeoPalette`), with contrast tests.
- The classic palette keeps its blue, lime and red, each once. Success
  is its lime: `NeoColors.success` takes `NeoPalette.accent`, with no
  second entry in the palette. Warning is a flat yellow (`#FEF222`).
  Both are under ink text.
  The info toast takes the surface colors, so that it does not look like
  a success toast in the dark theme, where the inverse colors are lime.
- The red reads as text on paper (4.6:1) but not on ink (3.7:1), so
  text in danger, such as a field's error, takes `NeoColors.dangerText`:
  the red itself on light themes, the red a quarter of the way to white
  on dark ones; borders, shadows and fills keep `danger`.
- The palette is seven colors, as neo_ui's brand colors but without its
  near-duplicates: ink, paper, white, primary, accent, warning, danger.
  Every other shade is mixed from them in `NeoColors.light` and `.dark`:
  the dark background is ink itself, dark surfaces are ink 4% toward
  white, disabled fills paper 5% toward ink (light) or ink 8% toward
  white (dark), muted text paper 62% (light) or 33% (dark) toward ink,
  the scrim ink at 60%. Shades mixed from the palette follow a replaced
  color, where separate entries would have to be replaced in step; the
  contrast tests cover them, the disabled pair included.
- The toast's close button is a bare icon in the toast's colors: a boxed
  button's shadow vanishes on a toast as dark as the shadow, which a
  custom style may make.

## Consequences

- No Material, and no `ScaffoldMessenger`-like widget to add to an app:
  `showNeoToast` needs only an `Overlay`, which `WidgetsApp` has. The
  dialog and the sheet need a `Navigator`.
- Toasts are not queued: a new one replaces the shown one, as most
  toasts in apps do. A queue can be built on `NeoToastController.closed`.
- Adding `success`, `warning` and `scrim` is a breaking change for anyone
  building `NeoColors` by hand; before 1.0 this is accepted.
- Dialogs, sheets and toasts keep the kit's black shadows. A blue shadow
  and an outline like a focused field's ring (blue, then white) were
  tried and dropped: the ring reads as keyboard focus and doubles a
  focused button's ring inside, and a white one vanishes on the light
  page under a toast.

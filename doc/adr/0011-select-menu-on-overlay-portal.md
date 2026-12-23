# 0011. The select's menu is an `OverlayPortal`, not a `RawMenuAnchor`

**Status:** Accepted · 2026-12-23

## Context

`NeoSelect` opens a list of choices over the page, under its box. The
widgets layer offers two ways to do that in Flutter 3.35:

- `RawMenuAnchor`, the base of Material's menus. A root anchor closes
  its open submenus on a tap outside, but not itself: the app has to add
  that. It also brings submenu handling a select does not need.
- `OverlayPortal`, which shows a child in the nearest `Overlay` while
  keeping it in the box's place in the widget tree, so the menu inherits
  the box's theme, media query and focus scope.

A menu that stays open while its page scrolls floats over the wrong
place; Material's `DropdownMenu` closes then, and so should the select.

## Decision

- The menu is the `OverlayPortal` child of the box, placed by a
  `CustomSingleChildLayout`: as wide as the box, under it, or above it
  when it does not fit under it and there is more room above, never
  under the system's padding or the keyboard.
- The box and the menu share a `TapRegion` group: a tap outside both
  closes the menu; a tap on the box toggles it.
- The menu closes when the nearest `Scrollable` around the box starts to
  scroll.
- The menu is a `FocusScope`. On open, the chosen item (or the first
  enabled one) takes the focus; the arrows move it, Enter or Space
  chooses, Escape closes and gives the focus back to the box, Tab closes
  and moves on from the box.
- The box shows the focus ring while its menu is open, however it was
  opened, and while it has the keyboard's focus. A tap focuses the box,
  so the keyboard can go on from it, but once a tap has chosen an item
  the ring goes, as on a button.
- A tap outside closes the menu and takes the focus away; scrolling the
  page closes the menu and leaves the focus on the box. Text fields do
  the same (below).
- A tap outside a text field takes its focus away on every platform, and
  closes the text selection menu. Flutter's default keeps the focus on
  phones and drops it on the pointer going down on desktops, so a drag
  of the page there also drops it. A tap is told from a scroll by where
  the pointer comes up: within the slop of a tap from where it went down
  (`NeoOutsideTap`, shared by both). The focus leaves after the tap's own
  handlers, so a tap on another field moves the focus there.
- The box reuses `NeoTextFieldStyle` (from `NeoThemeData.textField`):
  a select sits in forms next to text fields and must look like them.
  The menu has its own `NeoMenuStyle` in `NeoThemeData.menu`, so future
  menus (a context or overflow menu) share it.
- `NeoInteraction` gains `expanded`, `semanticValue` and `semanticHint`,
  so screen readers read the box as a collapsed or expanded button with
  its chosen value.

## Consequences

- No dependency on Material and no work-around for the root anchor.
- The menu's placement and dismissal are ours to keep right: they are
  covered by widget tests (below, above, long lists, outside tap, scroll,
  keyboard) and goldens.
- Type-to-search and a filterable select are not included; they can be
  added later on the same menu.

## Implementation notes (the menu follows a scroll)

Closing the menu when the page scrolls proved wrong in use: a drag to
see what is around the select closed what was just opened. The menu now
stays open and moves with the box instead:

- It follows the box with a `CompositedTransformFollower` linked to the
  box (as `RawAutocomplete` does), so it keeps its place under or above
  the box while the page scrolls, with no frame of lag, and its items
  take taps where they are drawn.
- The room around the box when the menu opens still decides its side
  and height; they do not change while it is open.
- A scroll or a drag of the page keeps the menu and the focus; only a
  tap outside closes it and takes the focus away. The bullet on closing
  when the nearest `Scrollable` scrolls no longer holds.

## Implementation notes (the press of a chosen item)

In a menu that scrolls, a tap reaches an item only when the finger lifts
(the scroll view first waits to tell a tap from a drag), so the item's
press never showed: the menu closed at once. The menu now closes
`NeoMotion.pressHold` after a choice, and the item to start on is fixed
when the menu opens, so a choice does not rebuild the pressed item.

## Implementation notes (the focus ring after a choice)

The ring follows the focus as on a text field: the box shows it while it
has the focus, given by a tap or the keyboard, and keeps it after a
choice by a tap too; a tap outside takes the focus and the ring away.
This replaces the rule above that a choice by a tap drops the ring.

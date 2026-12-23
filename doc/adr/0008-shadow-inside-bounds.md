# 0008. Hard shadow is part of the surface's size

**Status:** Accepted · 2026-12-23 · Supersedes [0005](0005-shadow-outside-bounds.md)

## Context

ADR 0005 painted the shadow outside the bounds, like CSS `box-shadow`, so
that the box itself aligned exactly. Trying the buttons showed the cost:

- The eye reads box and shadow as one object, so the finger aims at the
  middle of both. A touch on the shadow did nothing.
- Every clipping parent (a scroll view's edge, `ClipRect`) cut the shadow
  off unless the caller added `NeoMetrics.shadowInsets` by hand.
- Neighbours closer than the shadow overlapped it.

## Decision

- A surface's size is its box plus room for its shadow on the sides the
  shadow falls to. The box sits on the opposite sides.
- The room comes from `shadowSpace`, which defaults to `shadowOffset`.
  Components that change the shadow with state (longer on hover, none
  when disabled) pass the resting offset, so the size never changes with
  state and neighbours never move. The part of a shadow beyond its room
  is painted outside the bounds.
- Hit testing covers the whole surface, box and shadow.
- Pressing still only repaints: the box moves toward the room by
  `NeoMetrics.pressDepth` of the shadow offset (half by default) and the
  shadow disappears. The move is rounded to whole device pixels, so any
  depth keeps the edges sharp. Buttons resolve the pressed shadow to the
  resting offset, so a press moves the same, hovered or not.
- Component sizes (button heights, `minimumSize`) are box sizes; the
  shadow is added to them. `NeoMetrics.minTapTarget` counts the whole
  surface.

## Consequences

- The whole visible control reacts to touch; clipping parents and tight
  rows need no extra room.
- What is centred is box plus shadow, so the box sits half a shadow
  (3 px by default) up and left of the centre. That matches how the
  object is seen; left and top edges still line up with the content
  beside it.
- `neo_ui`'s problem stays solved: room is reserved once in layout and
  interaction never re-runs layout.

# 0005. Hard shadow painted outside the bounds

**Status:** Accepted · 2026-12-22

## Context

`neo_ui` reserved the shadow's space in layout (right and bottom padding
equal to the offset). Nothing got clipped, but every box was visually
off-centre, and the press animation animated `margin` through
`AnimatedContainer`, re-running layout on every frame.

## Decision

- `NeoSurface` is a custom render object. Its size is the size of the box
  itself; the hard shadow is painted outside its bounds, like CSS
  `box-shadow`.
- Border and shadow are painted as filled rects / rounded rects, not as a
  `BoxShadow` (no blur is ever needed).
- Pressing translates the box into its shadow at paint time. Layout is
  never affected by interaction state.
- Hit testing covers the box, not the shadow.
- The kit provides a helper (`NeoShadowPadding` / `metrics.shadowInsets`)
  so scroll views and clipping parents can leave room for shadows.

## Consequences

- Alignment is exact and the press animation is paint-only.
- A parent that clips (`ClipRect`, a scroll view's edge) can cut the
  shadow; callers add the shadow inset where that matters. The gallery
  shows how.

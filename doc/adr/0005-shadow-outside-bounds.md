# 0005. Hard shadow painted outside the bounds

**Status:** Superseded by [0008](0008-shadow-inside-bounds.md) · 2026-12-22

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

## Implementation notes (step 2)

- `NeoSurface` resolves theme values; `NeoSurfaceBox` / `RenderNeoSurface`
  take every value explicitly. Only `borderWidth` triggers layout.
- `RenderNeoSurface` listens to the `press` listenable itself while
  attached, so an animated press calls only `markNeedsPaint`.
- The shadow stays in place and the box slides over it; at `press == 1`
  the shadow is not painted at all.
- When the box is not fully opaque, the shadow is cut out under it, as
  CSS `box-shadow` does, so it never shows through a translucent fill.
- The focus ring surrounds the box together with its resting shadow, so
  the shadow never pokes through the ring. A sharp box keeps a sharp ring
  (`RRect.inflate` would round it).
- The helper for clipping parents is `NeoMetrics.shadowInsets` /
  `NeoMetrics.insetsFor(offset)`, not a separate widget.

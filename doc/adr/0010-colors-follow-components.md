# 0010. A color comes with the component that needs it

**Status:** Accepted · 2026-12-23

## Context

`NeoColors` was laid out up front with roles for components that do not
exist yet: `success` and `warning` (with their `on` colors) for status,
`surfaceMuted` for quiet fills, `hairline` for thin lines and `scrim` for
dialogs; `NeoPalette` had `success`, `warning`, `hairlineLight` and
`hairlineDark` behind them. After toggles and text fields no component
used any of them. Unused roles still cost: an app theming the kit has to
pick values for them, contrast tests check them, the gallery shows them,
and their values are guesses made before the component that would show
whether they work.

## Decision

- Remove the unused roles: `success`, `onSuccess`, `warning`,
  `onWarning`, `surfaceMuted`, `hairline` and `scrim` from `NeoColors`,
  and `success`, `warning`, `hairlineLight` and `hairlineDark` from
  `NeoPalette`.
- A color is added only together with the component that uses it, and
  with its contrast test: `scrim` with dialogs, `success` and `warning`
  with a status component such as a toast or an alert.
- `paperMuted` and `nightMuted` stay: they are `disabled` in the light
  and dark themes.

## Consequences

- Every role in `NeoColors` is used by at least one component, so a
  change to a color shows somewhere, in the gallery and in goldens.
- Adding a role later is a breaking change for anyone who builds
  `NeoColors` or `NeoPalette` by hand with all its required colors;
  before 1.0 this is accepted.

Superseded in part by ADR 0012: the palette's muted and night shades are
gone; the schemes mix them from the seven palette colors.

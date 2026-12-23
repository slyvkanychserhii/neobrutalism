## 0.0.1 (unreleased)

- Package skeleton: lints, CI, bundled Oswald and Manrope fonts, example gallery.
- Theme: `NeoPalette`, `NeoColors` (light and dark), `NeoMetrics`,
  `NeoSpacing`, `NeoTypography`, `NeoMotion`, `NeoThemeData`, `NeoTheme`,
  `AnimatedNeoTheme` and `context.neo`.
- Primitives: `NeoSurface` (border, hard shadow that is part of its size,
  paint-only press, focus ring) on a custom `RenderNeoSurface`, and
  `NeoInteraction` (pointer, keyboard, focus, hover, instant press,
  haptics, semantics) on `WidgetStatesController`.
- `NeoMetrics.focusRingWidth`, `focusRingGap` and `pressDepth`.
- Buttons: `NeoButton` (primary, secondary, accent, danger; small, medium,
  large; icons), `NeoIconButton` and `NeoLinkButton`, styled by
  `NeoButtonStyle` and `NeoButtonThemeData` / `NeoButtonTheme`, available
  as `NeoThemeData.button`.
- Content: `NeoCard` (plain or interactive), `NeoChip` (toggle, icon,
  delete), `NeoBadge` (primary, secondary, accent, danger; label, count,
  dot; inline or on a child) and `NeoDivider` (horizontal with an optional
  label, vertical), styled by `NeoCardStyle`, `NeoChipStyle`,
  `NeoBadgeStyle` and `NeoDividerStyle` in `NeoThemeData`.
- `NeoGlyph`: painted check, cross and dash marks, so the core needs no
  icon font.
- Toggles: `NeoCheckbox` (with tristate), `NeoRadio` (optionally
  toggleable) and `NeoSwitch`, each with an optional wrapping label that
  toggles too, styled by `NeoCheckboxStyle`, `NeoRadioStyle` and
  `NeoSwitchStyle` in `NeoThemeData` (`switchStyle`, since `switch` is a
  keyword).
- `NeoInteraction.mixed`, `toggled` and `inMutuallyExclusiveGroup` for
  screen readers.

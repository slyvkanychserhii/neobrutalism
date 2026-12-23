## 0.0.1 (unreleased)

- Package skeleton: lints, CI, bundled Oswald and Manrope fonts, example gallery.
- Theme: `NeoPalette`, `NeoColors` (light and dark), `NeoMetrics`,
  `NeoSpacing`, `NeoTypography`, `NeoMotion`, `NeoThemeData`, `NeoTheme`,
  `AnimatedNeoTheme` and `context.neo`. `NeoColors` has only the roles
  components use: a color comes with the component that needs it.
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
- `NeoIcons`: the 4304 icons of Material Symbols Sharp at weight 700,
  bundled as a font (Apache 2.0); components use them for their marks.
- Toggles: `NeoCheckbox` (with tristate), `NeoRadio` (optionally
  toggleable) and `NeoSwitch`, each with an optional wrapping label that
  toggles too, styled by `NeoCheckboxStyle`, `NeoRadioStyle` and
  `NeoSwitchStyle` in `NeoThemeData` (`switchStyle`, since `switch` is a
  keyword).
- `NeoInteraction.mixed`, `toggled` and `inMutuallyExclusiveGroup` for
  screen readers.
- `NeoTextField`: label, hint, helper and error text, prefix and suffix,
  a clear button, a counter with `maxLength`, password with a show and
  hide button, multiline,
  read-only and disabled, on Flutter's `EditableText`; styled by
  `NeoTextFieldStyle` in `NeoThemeData`.
- `NeoTextSelectionControls` (square selection handles) and
  `NeoTextSelectionToolbar` (the context menu), with
  `neoContextMenuBuilder`, which keeps the basic items (cut, copy, paste,
  select all) and Google Translate's item on Android
  (`neoIsTranslateAction`), and uses the system menu on iOS 16 and later.
- `NeoMaskFormatter`: input by a template (`(###) ###-##-##`,
  `##.##.####`) for `inputFormatters`, with `unmask`, `isComplete`,
  `format` and `hint`.
- `NeoTextMagnifier`: the magnifier over the text under the finger on
  Android and iOS, a bordered box with a hard shadow.
- `NeoSelect` and `NeoSelectItem`: a field like `NeoTextField` that opens
  a menu of choices below it, or above when there is more room there;
  keyboard, outside tap and page scroll handled; the menu is styled by
  `NeoMenuStyle` in `NeoThemeData.menu`.
- `NeoInteraction.expanded`, `semanticValue` and `semanticHint` for
  screen readers.
- A tap outside a `NeoTextField` or a `NeoSelect` takes the focus away,
  on every platform; scrolling the page keeps it.

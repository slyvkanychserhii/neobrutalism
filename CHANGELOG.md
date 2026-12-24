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
- `NeoTextSelectionControls` (triangle selection handles) and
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
  it follows the box while the page scrolls; the menu is styled by
  `NeoMenuStyle` in `NeoThemeData.menu`.
- `NeoInteraction.expanded`, `semanticValue` and `semanticHint` for
  screen readers.
- A tap outside a `NeoTextField` or a `NeoSelect` takes the focus away,
  on every platform; scrolling the page keeps it.
- Overlays: `NeoDialog` with `showNeoDialog`, `NeoBottomSheet` with
  `showNeoBottomSheet` (drag down to close) and `NeoToast` with
  `showNeoToast` (info, success, warning, danger; action, close, swipe,
  `NeoToastController`), styled by `NeoDialogStyle`, `NeoSheetStyle` and
  `NeoToastStyle` in `NeoThemeData`.
- The bottom sheet is a flat panel on the screen's bottom edge, from
  side to side, with a border along its top.
- Colors for them: `NeoColors.scrim`, `success`, `onSuccess`, `warning`
  and `onWarning`; success is the palette's lime, the scrim its ink at
  60%.
- `NeoPalette` is seven colors, each once: ink, paper, white, primary
  (blue), accent (lime), warning (yellow) and danger (red). The schemes
  mix the shades they need (dark surfaces, disabled fills, muted text,
  red text on dark) from them, so a replaced color carries over to its
  shades.
- `NeoSelect`: a chosen item shows its press before the menu closes,
  also in a menu that scrolls.
- `NeoTextField`: in a multiline field the selection of a line's last
  word, and its end handle, end with the word, not at the width of the
  longest line (selection boxes are tight).
- `NeoTextField` and `NeoSelect` press into their shadow while held, as
  buttons do, unless they already have the focus; a move past a tap (a scroll) lets go, and a field's own
  buttons press alone.
- `NeoColors.dangerText`: the red for text, such as a field's error; the
  danger color in the light theme, lifted toward white in the dark one,
  where danger reads poorly.
- `NeoSlider`: a bordered track filled up to a square thumb with a hard
  shadow; tap or drag to move it, optional `divisions` marked on the
  track, a `label` above the thumb while it is held, `minLabel` and
  `maxLabel` under the ends of the track, arrow, Page and
  Home/End keys, screen reader steps, right to left. Styled by
  `NeoSliderStyle` in `NeoThemeData.slider`.
- `NeoSegmentedControl` and `NeoSegment`: two to a handful of choices in
  one bordered bar with a hard shadow, the chosen one in the inverse
  colors; labels, icons or both, a disabled segment, Tab between
  segments, equal widths or a given width shared. Styled by
  `NeoSegmentedControlStyle` in `NeoThemeData.segmentedControl`.
- `NeoAutocomplete`: a text field that suggests options as one types, in
  the menu of `NeoSelect` under the field's box. Tap or arrows and Enter
  to choose, Escape to hide; the focus stays in the field. Options of any
  type through `displayStringForOption`. Styled by `NeoThemeData.textField`
  and `NeoThemeData.menu`.
- `NeoTabBar`, `NeoTab` and `NeoTabView`, after neo_ui's tabs: a row of
  titles in the display font over a line, the others muted, the current
  one on a thick bar; equal widths or `scrollable`, keeping the
  current tab in view; labels, icons or both, a disabled tab, Tab and
  arrows between tabs; read as a tab bar of tabs. `NeoTabView` shows the
  current page and keeps the others' state. Styled by `NeoTabBarStyle` in
  `NeoThemeData.tabBar`.
- `NeoInteraction.semanticsRole`, for a role such as a tab.
- `NeoNavigationBar` and `NeoNavigationDestination`: the bar at the bottom
  of an app's main screens under a thick border, destinations sharing
  its width, the current one an accent block in a border; capital
  labels, a selected icon, a badge in the corner (such as a `NeoBadge`
  count), a disabled destination; padded by the system's
  insets; read as a tab bar of tabs. Styled by `NeoNavigationBarStyle` in
  `NeoThemeData.navigationBar`.
- `NeoTopBar`: the bar at the top of a screen, as in neo_ui: a back
  button, the title in capitals, actions at the end, on the page with no
  fill or border. The back button shows with `onBack`, or by itself when
  the route can be left, and pops it. A long title shrinks for its
  longest word to fit, and wraps. Keeps out of the system's top insets;
  the title is read as a heading. Styled by `NeoTopBarStyle` in
  `NeoThemeData.topBar`.
- `NeoListTile` and `NeoListGroup`, after neo_ui's list row and group: an
  icon or a leading widget, a title and a subtitle, a value and a chevron
  or any trailing widget; a button with `onTap` (the accent when hovered
  or pressed), `destructive`, disabled. A group puts rows in a bordered
  box with a small hard shadow, split by thin lines, under a capital
  title. Styled by `NeoListTileStyle` and `NeoListGroupStyle`.
- `NeoAvatar` and `NeoAvatarSize`: a square of the accent in a border
  with a photo, initials or an icon; the photo falls back to them when
  it fails. Styled by `NeoAvatarStyle`.
- `NeoProgressBar` (determinate, or a sliding block when indeterminate),
  `NeoStepsProgress` (a row of squares) and `NeoSpinner` (three squares
  lit in turn), as in neo_ui; all still when animations are off. Styled by
  `NeoProgressStyle`.
- `NeoAccordion`: a bordered section whose header opens and closes its
  content, the header turning to the accent and the chevron over, as in
  neo_ui; read as expanded or not. Styled by `NeoAccordionStyle`.
- `NeoTooltip`: a short message in a small inverse box with a hard
  shadow, under its child or above it, shown by a resting mouse or a long
  press, one at a time, following the page as it scrolls. Styled by
  `NeoTooltipStyle`.
- `NeoMenuButton` and `NeoMenuItem`, after neo_ui's menu button: an icon
  button (three dots by default) that opens a menu under it, aligned to
  its end, or above it; entries with icons, destructive (a red icon) or
  disabled; closed by a choice, a tap outside, back or Escape; keyboard
  focus on the entries. It looks like `NeoSelect`'s menu.
- `NeoTimeField` and `NeoDurationField`, after neo_ui's time field: a
  field that opens a bottom sheet of wheels, the picked number in an
  accent frame. A time of day on the 24-hour clock (`NeoTimeOfDay`) or a
  duration, as for a timer; `units` chooses the wheels (hours, minutes,
  seconds), `minuteStep` and `secondStep` their steps, and `max` the
  longest duration. Wheels turn by dragging, a tap on a number, the arrow
  keys or a screen reader. Also `showNeoTimePicker`,
  `showNeoDurationPicker`, `NeoTimePickerLabels`, `NeoTimePickerStyle`
  (`NeoThemeData.timePicker`) and `NeoPickerField`, the field's box, for
  pickers of your own.
- `NeoCalendar` and `NeoDateField`, after neo_ui's calendar and date
  field: a month of days, the chosen one in the accent, today framed,
  with buttons to the months around; `firstDate` and `lastDate` bound
  the days. The field opens it in a bottom sheet, and a day picks it.
  The days take the focus as one: the arrow keys move across and down,
  also to other months, Page Up and Page Down by a month. Names and
  formats come from `NeoCalendarLabels`, English by default, the week
  from Monday or another day. Also `showNeoDatePicker` and
  `NeoCalendarStyle` (`NeoThemeData.calendar`).
- `NeoPickerPresentation`: the time, duration and date fields and their
  `show` functions open their picker in a bottom sheet (the default) or,
  with `presentation: NeoPickerPresentation.dropdown`, in a dropdown
  under the field's box, as the menu of a select: as wide as the box or
  wider, above it where there is no room below; a tap outside or Escape
  closes it.
- The time, duration and date fields focus their box when tapped, as a
  text field or a select: its focus ring shows while it has the focus,
  while its picker is open, and again when the picker closes; a press
  on a focused box does not sink it.
- `NeoRangeSlider` and `NeoRangeValues`: a slider with two thumbs for a
  range, filled between them, with the look of `NeoSlider`
  (`NeoThemeData.slider`). A tap moves the nearer thumb, a drag moves it
  along; the thumbs do not pass each other. Each thumb takes the focus
  and the keys on its own and is read as a slider; `startLabel` and
  `endLabel` show over a held thumb, `minLabel` and `maxLabel` under the
  ends, and `divisions` snaps them to steps.
- `NeoStepper`, after neo_ui's stepper: a number changed a step at a time
  by − and + buttons, in a box with its label over the value;
  `NeoStepper.compact` is − value + for a quantity in a row. `min`, `max`
  and `step` bound and size the steps; a held button repeats; the arrow
  keys step it; screen readers read it as an adjustable value. Also
  `NeoStepperStyle` (`NeoThemeData.stepper`).
- `NeoTable`, `NeoBarChart` and `NeoTimeline`, after neo_ui's. The table
  has a header in the inverse colors that sorts by a column when given
  `onSort`, rows in two alternating fills, numeric columns lined up at the
  end, and words never broken; `scrollable` makes it scroll sideways. The
  bar chart shows a short series of bars with their values and labels,
  one of them highlighted. The timeline lists steps done, current and
  upcoming, by the shape of their markers. Also `NeoTableStyle`,
  `NeoBarChartStyle` and `NeoTimelineStyle` (`NeoThemeData.table`,
  `.barChart` and `.timeline`).
- `NeoCardTile`, after neo_ui's tile: a card in a row with a colored
  leading block for a short code or an icon, the title in capitals over a
  subtitle, and an arrow when it can be pressed; it lies flat otherwise.
  Also `NeoCardTileStyle` (`NeoThemeData.cardTile`).
- `NeoNotice`, after neo_ui's: a notice in the page's flow with a colored
  icon block for its kind (info, tip, success, warning, danger), a title,
  a message, an optional action and a close button. Also
  `NeoNoticeStyle` (`NeoThemeData.notice`).
- `NeoWizard`, a form in steps: a `NeoStepIndicator` at the top, the
  current step's content, and back and next buttons, the last one
  finishing; a step can keep next off until it is filled in, and a done
  step's marker goes back to it. `NeoStepIndicator` is the row of
  numbered markers on its own. Also `NeoStepIndicatorStyle`
  (`NeoThemeData.stepIndicator`).
- The Material bridge, `package:neobrutalism/material.dart`:
  `NeoThemeData.toMaterialTheme()` for Material widgets in the kit's
  look, `NeoMaterialBridge` to give a `MaterialApp`'s theme to the kit,
  `NeoMaterialBorder`, a bordered shape with a hard shadow for Material
  widgets, and `NeoMaterialCalendarLabels` from Material's localizations.

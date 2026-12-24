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

## Implementation notes (step 6, text field)

- **Flutter edits, the kit draws.** `NeoTextField` wraps `EditableText`
  with a `TextSelectionGestureDetectorBuilder`, as Flutter's own fields
  do, so typing, the cursor, selection, shortcuts, undo, IME, autofill and
  scrolling are Flutter's. The kit only adds the box, label, hint,
  helper, error, counter, clear button, handles and menu, all from
  `widgets.dart`, so the core still needs no Material.
- **States.** Hovered, focused, disabled and `WidgetState.error` (set by
  `error`). Focus lifts the shadow by 2 px and paints it in
  `NeoColors.focus` instead of drawing the focus ring: the caret already
  marks the field, and a ring around a box with a coloured shadow was
  noise. An error turns border and shadow `danger`. There is no press:
  moving the box under a finger that is placing the cursor would move the
  text.
- **One semantics node.** Label, hint, helper or error and the error flag
  (`validationResult`) go on the `EditableText` node; the visible label
  and texts below are excluded, so a screen reader reads each once.
- **Handles and menu.** Square handles (`NeoTextSelectionControls`) and a
  bordered row of text buttons (`NeoTextSelectionToolbar`), labelled from
  `WidgetsLocalizations`. On iOS 16 and later the system menu is used
  instead, which can paste without a permission prompt. The controls have
  value equality: `EditableText` rebuilds its selection overlay, and
  hides the handles, whenever its controls change, and the field builds
  them anew on every build.
- **Buttons in the box** (clear, and show or hide a password) are 40 px
  zones with an icon-sized mark. The last one reaches the inside of the
  border, so its mark lines up with the padding of the text, and the
  zones fit the box, so it does not grow when the clear button appears.
  Only the text has vertical padding.
- **The menu keeps the basic items** (cut, copy, paste, select all, and
  items an app labels itself); look up, search and share are left out.
  A tap outside the field does what Flutter's fields do: phones keep the
  focus and the menu, desktops drop both. Closing the menu there, as
  native apps do, was tried and dropped for the standard behaviour.
- **The keyboard is the app's to avoid.** A field scrolls itself into
  view, but only within a scroll view that ends above the keyboard; a
  Scaffold does that, and the gallery pads its list by
  `MediaQuery.viewInsetsOf(context).bottom`.
- **An overlay is needed**, as for every `EditableText`. Apps with a
  navigator have one; a bare `WidgetsApp.builder`, as in the gallery,
  must add it.

## Implementation notes (icons)

- `NeoGlyph`, the painted marks of step 4, is gone: components use
  `NeoIcons`, see [ADR 0009](0009-material-symbols-icons.md).

## Implementation notes (feedback on chips and fields)

- **One focus look.** A focused text field shows the focus ring of
  `NeoSurface`, like every control, instead of a lifted shadow in the
  focus color: one sign of focus across the kit. Drawing the ring over a
  child that pushes layers (`EditableText` does) failed on the canvas
  taken before the child; `RenderNeoSurface` now takes a fresh one.
- **Buttons inside a control keep their colors.** The cross of a chip
  no longer inverts: hovering or pressing it lifts and presses the whole
  chip, like any chip, without toggling it. The clear and eye buttons of
  a field change nothing on hover or press. Both show keyboard focus as
  a thin outline.
- **Selection as Flutter does it.** Gestures, handles and the menu
  follow Material's `TextField`, which shares the code below it: a tap
  shows a cursor handle on touch screens (not in an empty field), a tap
  on it toggles the menu, a long press brings the selection into view.
  Only the look is the kit's, and one thing more: the cursor handle goes
  with the fourth blink of the cursor without a change
  (`NeoTextField.cursorHandleTimeout`, 3.5 s), where Flutter leaves it.
  Hiding it altogether was tried and dropped.
- **Menu: the basics and translate.** Cut, copy, paste, select all, and
  of the text actions Android apps add (`ACTION_PROCESS_TEXT`) only
  that of Google Translate: other translators (DeepL, Papago, ...)
  crowded the menu. Flutter gives these items a label alone, so the field
  lists the actions itself and keeps the label of the one whose id, the
  class of the app's activity, is in `com.google.android.apps.translate`.
  The system menu of iOS 16+ has no translate item Flutter could ask
  for, so iOS has none.
- **A magnifier of the kit.** Flutter's widgets have no magnifier of their
  own (Material and Cupertino do), so the field had none: nothing showed
  the text under the finger. `NeoTextMagnifier` places itself as
  Material's does and looks like the kit: a bordered box, a hard shadow
  drawn outside the lens. It shows on Android and iOS, as there.
- **Stable builders.** `EditableText` recreates its selection overlay,
  hiding the handles, when its menu builder or magnifier configuration
  changes; the field keeps one of each per state.
- **Masks are a formatter.** Input by a template is `NeoMaskFormatter`, a
  `TextInputFormatter` for `inputFormatters`, as Flutter does input
  rules, not a `mask` parameter of the field: it works with any
  `EditableText`, and the field stays as it is. The edit is read as a
  change of the old text, so a key typed in the middle, a paste over a
  selection and an erased fixed character each do what they look like;
  text put in by code is read whole. Nothing is guessed: slots take the
  characters they accept, in order, and fixed characters typed by hand
  are dropped, as in `mask_text_input_formatter` and Google's own forms.
  Matching typed characters to fixed ones swallowed a 3 or an 8 typed
  first in `+38 (0##)`. A start that never changes, such as `+38`, is
  the field's `prefix`, not part of the mask; the field styles a text
  prefix or suffix as its input. Recognising a country code in a pasted
  number needs `libphonenumber` and is left to apps. Fixed characters show once
  a slot after them is filled, so the text never ends in them. A hint
  with the remaining template drawn inside the field was left for later:
  it has to follow the text as it scrolls.
- **Buttons on the shared support.** Buttons came before
  `style_support.dart` and kept their own copies: `NeoButtonLayers`,
  the enabled-only and enabled-or properties, and the lerp helpers. They
  now use `NeoStyleLayers<NeoButtonStyle>` (built by `neoButtonLayers`),
  `EnabledOr`, `enabledOnly`, `lerpBoth`, `lerpStates` and `lerpPick`,
  like every other component; nothing a user sees changed.
- **The switch of neo_ui.** The switch went back to the look of neo_ui,
  with the kit's colors and the toggles' shadow: a track, and inside it,
  2 px off the border, a square thumb with a thin border. The thumb is
  the square of a checkbox, 32 px with a 24 px mark, so the track grew
  to 76×42 from neo_ui's 60×34, keeping its shape. The block thumb as
  high as the track, sitting on the track's border, was dropped: the
  user preferred neo_ui's. neo_ui's switch has no shadow; tried flat, it
  lost the press and stood apart from the checkbox and radio, so it
  keeps theirs.

## Implementation notes (fields press like buttons)

`NeoTextField` and `NeoSelect` press into their shadow while a pointer
is down on them, as buttons do, with `NeoSurface.pressed`. The select
gets it from `NeoInteraction`. The text field's gestures belong to text
selection, so it follows the pointer with a `Listener`: a move past the
slop of a tap (a scroll, a selection drag) lets go, and a pointer that
goes down on the field's clear or reveal button presses only the button.
A field that already has the focus (or a select whose menu is open)
takes a tap without a press: the press marks getting into the field.

## Implementation notes (triangle handles)

The selection handles are triangles, larger than the first squares: 26
wide and a quarter taller than wide, to be easy to grab. Under a cursor
an isosceles one whose apex, between its two equal sides, touches the
bottom of the cursor, centered on it (the cursor is painted to the right
of the caret's point, so the handle moves by half the cursor's width);
at the start and end of a
selection right triangles reaching outward, their upright side along the
selection's edge, so the two never overlap on a short selection. The
border is drawn inside the triangle, so its point stays on the text.

## Implementation notes (slider)

`NeoSlider` follows Flutter's slider for input: a tap down moves the
thumb there, a horizontal drag moves it along, and a vertical drag loses
to a scroll view. A tap that loses to the drag is ended in a microtask
unless the drag started, so a change that begins as a tap and goes on as
a drag reports one start and one end. The thumb is a `NeoSurface` that
presses while the change goes on (and `NeoMotion.pressHold` after a press
no frame has shown); the track is painted, filled from the start up to
the thumb's middle, which travels between half a thumb from either end.
Keys change the value by one division, or a twentieth of the range
without divisions; each key or screen reader step reports a start, the
change and an end.

With `divisions` the track has a thin mark at each step between the
ends, in the border color beyond the thumb and the on-primary color over
the fill; marks closer than 8 px are left out, as on a long range they
would only crowd. A `label` shows above the thumb while it is held, as
Flutter's value indicator, in the inverse colors; it paints over what is
above the slider, without an overlay, so it needs no `Overlay` and moves
with the thumb in the same frame.

`minLabel` and `maxLabel` name the ends in small muted text under the
track, from its start and to its end (the middles of the thumb at either
end). They lie outside the slider's gesture area: a tap on them does not
move the thumb. Screen readers do not read them; they read the value.

## Implementation notes (segmented control)

`NeoSegmentedControl` is one `NeoSurface` (border and small shadow, no
press: it is a group, not a button) holding a row of `NeoInteraction`
segments split by lines of the border width. The segments get equal
widths from `IntrinsicWidth` around a row of `Expanded`, so the bar is as
wide as its widest segment times their number, or shares a width it is
given. Each segment is a button in a mutually exclusive group for screen
readers, focused by Tab, chosen by Enter or Space. Chosen takes the
inverse colors (as a chosen chip); hover and press take the primary
ones, since in the dark theme the inverse is the accent and an accent
hover would look chosen. The focus ring is drawn inside the segment:
outside, it would lie on the bar's border and the neighbours. On a
chosen segment it takes the segment's text color, as the focus color can
be the chosen fill itself (lime in the dark theme).

## Implementation notes (autocomplete)

`NeoAutocomplete` shares the menu of `NeoSelect` (its placement, panel
and item look, in `components/menu/menu_core.dart`, not exported) and
takes `NeoThemeData.menu`, so the two menus look the same and are styled
in one place. Unlike the select's, its menu never takes the focus: the
field keeps typing, the arrow keys move a highlight drawn as the focused
item, and Enter or Escape act only while the menu shows (otherwise they
go on to the field: Enter submits). The highlight shows only with a
keyboard; on a touch screen it would mark an option the finger has not
chosen. The menu lies under the field's box, not under its helper text:
a non-exported `NeoFieldAnchor` above a `NeoTextField` makes the field
give its box a key and a layer link.

## Implementation notes (tabs)

`NeoTabBar` is controlled, like the other choosers: the app keeps the
index and switches the content, with `NeoTabView` (an `IndexedStack` of
tab panels) or anything else; there is no tab controller and no swipe
between pages. The tabs follow neo_ui's: they lie on the page with no surface of their
own, titles in the display font at 20, the others muted; the current
one stands on a bar 5 thick of the border's color, over a line of the
border's width under the whole row (drawn outside the scroll view, so
it spans the bar when scrolling tabs do not reach its end). The bar shows at once, with no slide, as presses
do. Hover and press take the accent, as links; the focus ring is drawn
inside the tab, above the bar. Screen readers get the tab bar and tab
roles (`NeoInteraction.semanticsRole`); a scrolling bar keeps the tab
bar inside the scroll view, so its children are the tabs.

## Implementation notes (navigation bar)

`NeoNavigationBar` follows neo_ui's bottom navigation, and is controlled,
as the tab bar. It is a surface with a thick border along its top only
and no shadow: it lies on the screen's edge, where a shadow would have
nowhere to fall. Its fill reaches under the system's bottom and side
insets, its destinations stay out of them. The current destination is a
block of the accent in a border of the border's width, its icon and
capital label (the display font, bold, at 12) in the accent's text color; hovered or pressed, the others
show the border alone. A badge is any widget in the destination's top end
corner, as far from the top as from the side; screen readers get the
label, then the badge. The focus ring is drawn inside the border, in the
text color on the current destination (the dark theme's focus color is
the accent).

## Implementation notes (top bar)

`NeoTopBar` follows neo_ui's top bar: no surface of its own, a row at
least 56 high of a back button (a `NeoIconButton`), the title and the
actions. Without `onBack` it shows the back button as Flutter's app bar
does, when `ModalRoute.impliesAppBarDismissal`, and calls
`Navigator.maybePop`. The title is the theme's title style in capitals;
when its longest word would not fit the width, the font shrinks so that
it does (neo_ui's `fitLongestWord`), and the words wrap as usual, so a
long title never breaks inside a word. The bar pads its content by the
system's top and side insets and needs no `SafeArea` above it.

## Implementation notes (data display)

The list row and group, the avatar, the three progress widgets and the
accordion follow neo_ui. Where neo_ui had no states, ours take the kit's:
a tappable row is a `NeoInteraction` (the accent when hovered or
pressed, as a menu item; the focus ring inside, off the group's lines);
the accordion's header is one too, read as expanded or not, with the
open state passed to its colors as `WidgetState.selected`. A destructive
row paints only its leading icon in the danger text color; its text and
chevron stay readable. The accordion slides with `AnimatedSize`, which
cannot take a zero duration, so with animations off it shows and hides
its content at once. The progress widgets stop their animations then:
the sliding block rests in the middle, the spinner lights its middle
square.

neo_ui used Material's tooltip; `NeoTooltip` is the kit's own, in the
overlays layer: an `OverlayPortal` whose box is placed by a
`CustomSingleChildLayout` (under the child, above it when there is no
room, within the screen's margins) inside a `CompositedTransformFollower`
offset back to the overlay's origin, so it moves with the child as the
page scrolls. It shows after a resting mouse's wait or on a long press
(a recogniser that loses to a quick tap), hides when the mouse leaves or
a while after the finger lifts, and one shows at a time. It takes no
pointer and is read by screen readers as the child's tooltip.

## Implementation notes (menu button)

`NeoMenuButton` follows neo_ui's: the menu is a route (a `RawDialogRoute`
with a clear barrier and no transition), so a tap outside, the back
button and Escape close it, and the focus is held in it and given back.
Unlike the select's menu, it does not follow the button while the page
scrolls: the barrier keeps the page still. It is placed by a
`CustomSingleChildLayout` under the button and aligned to its end (its
start in right-to-left), 180 to 300 wide, above the button when it does
not fit below. Its panel and entries are those of the shared menu
(`menu_core.dart`), styled by `NeoThemeData.menu`; a destructive entry's
icon is red while it rests, and takes the mark's color when hovered or
focused. A choice is wrapped before it is returned, so a null value is
told from closing with nothing chosen.

## Implementation notes (time pickers)

The time and duration fields follow neo_ui's time field: a box like a
text field (`NeoPickerField`, shared with pickers to come) opens a bottom
sheet of `ListWheelScrollView`s, three numbers high, the middle one in an
accent frame. They live in `overlays/` as they open a sheet. Material's
`TimeOfDay` is out of the core and has no seconds, so a time of day is a
`NeoTimeOfDay`; a duration is a `Duration`. Both pickers are one sheet
over a duration: a time of day is its time since midnight, every wheel
goes round, and the hours are always there; a duration's first unit holds
the whole of it in that unit (90 minutes without hours) and does not go
round, and a pick past `max` turns the wheels back to it. The units are a
`Set<NeoTimeUnit>` that must follow one another. Values between steps go
down to a step. Each wheel takes the focus (the first one on opening):
the arrow keys turn it and a ring shows around its frame in keyboard
mode; a tap on the number above or below turns to it, a mouse can drag
it, and a screen reader reads it as an adjustable with its caption. The
texts are a `NeoTimePickerLabels`, English by default. The clock is
24-hour only: an AM/PM wheel can come later.

## Implementation notes (date picker)

`NeoCalendar` follows neo_ui's: the month and year between two icon
buttons, the weekdays' short names, then the days in rows of seven
(plain rows, not a grid view, so it sizes to its content in a sheet).
The chosen day is `WidgetState.selected`; today has a frame of its own
and is underlined, which the style's state colors cannot say. neo_ui
took the names from Material's localizations and `intl`; the core has
neither, so they are a `NeoCalendarLabels`, English by default, with
methods to override for other orders of a date; the Material bridge can
make one from Material's localizations. The days take the focus as one,
as a grid: only one of them (the last focused, the chosen one, today or
the first that can be chosen) is in the Tab order; the arrow keys move
the focus by days and weeks, Page Up and Page Down by months, turning the
month when they leave it, and stop at the limits. The calendar is a
focus traversal group, so Tab goes through its header before its days.
`NeoDateField` opens it in a bottom sheet (`showNeoDatePicker`) with the
days focused, and a tap on a day closes it with that day: there is no
Done button, as in neo_ui. The sheet's head, the title and the close
button, is shared with the time pickers.

## Implementation notes (picker presentations)

A picker shows in a bottom sheet or, as `NeoPickerPresentation.dropdown`
says, in a dropdown under its field. The dropdown is a route, as the menu
button's menu (`showNeoAnchored`, shared with it): a clear barrier keeps
the page still, closes on a tap or Escape, and holds the focus, so the
picker works as in the sheet. It does not follow the page, which cannot
scroll under it. `NeoAnchoredLayout` places it under the anchor's box,
lined up with its start (the menu: its end), above where it does not fit
below, and on the side with more room where it fits neither way, within
the screen's margins and insets. The fields anchor it to their box, not
to the label and texts around it, by a `GlobalKey` on `NeoPickerField`'s
box. It is as wide as the box, or as the picker needs where the box is
narrower: seven days of the least tap size for the calendar, 280 for the
wheels. It has no head: the field it hangs from says what it is for; the
time pickers keep their Done button, the calendar picks on a tap. Its
panel is the menu's, styled by `NeoThemeData.menu`. `NeoPickerField` is a field, not a
button: as the select's box, a tap focuses it and its ring shows while
it has the focus however it got it (not only by the keyboard), and while
its picker is open; the picker's route gives the focus back to it when
it closes. A press on a focused box does not sink it, as on a text field.

## Implementation notes (range slider)

`NeoRangeSlider` shares `NeoSlider`'s style and pieces (`slider_core.dart`:
the track painter, which now fills from one share of the track to
another, the label over a held thumb, the labels of the ends, the
defaults), and lays out the same way, so the two line up. Its values are
a `NeoRangeValues`, Material's `RangeValues` being out of the core. A
pointer takes the thumb nearer to it; where they meet, the one that can
move toward it, so they never lock. A thumb is held back by the other:
they may meet, not cross. Unlike the one-thumb slider, focus is per
thumb: each is its own focusable, keyed so it keeps its focus when they
are redrawn in another order (the last one moved on top), with its own
keys and its own slider node for screen readers.

## Implementation notes (stepper)

`NeoStepper` follows neo_ui's: a bordered box without a shadow, its label
in capitals over the value in the headline style, and two icon buttons
at its end, + the primary one; the compact one puts the value between
them, at a least width so they keep still as it changes. The value is a
`double`, as the sliders', with optional `min` and `max`; a step past a
limit stops at it, and each step is rounded to ten decimals so that
fractions add up as written (0.1 + 0.2 is 0.3). The buttons' long press
starts a repeat every 100 ms that a pointer up ends; while it runs, it
steps from the last value it gave, not the widget's, as the parent may
not have rebuilt yet. The value has its own adjustable node for screen
readers, besides the buttons; with either button focused, the up and
down arrow keys step too.

## Implementation notes (table, bar chart, timeline)

The three follow neo_ui's. `NeoTable` is a Flutter `Table` in a bordered
box with a small shadow. A non-numeric column's width is flexible but
never under its longest word, so text wraps between words; a numeric one
is as wide as its figures, which are of one width and lined up at the
end. The table does not sort its rows: a header given `onSort` is a
button that reports the column and the new direction, ascending first,
and the caller sorts. Hovered or pressed, such a header turns primary,
not the accent, which is the dark theme's inverse already; its focus
ring takes the header's text color for the same reason. The header's
semantics are merged into one node, a header and a button with the
sort order as its value.

`NeoBarChart` sizes the bars to the room left under the values, the
tallest or `maxValue` reaching its top, and a zero shows as a bar of the
border's width. Its texts grow with the text scale only to 1.3 times,
so that a chart keeps its shape. Each bar is read as its label and
value.

`NeoTimeline`'s markers keep room beside them for the current marker's
shadow, so that the line and the texts line up from step to step; the
current marker's arrow turns for right to left. Each step is one node,
read with its state in `stateLabels`' words.

## Implementation notes (card tile, notice)

`NeoCardTile` is a `NeoCard` with no padding around a row of blocks
parted by lines, so that the card's surface, press and focus are the
card's, styled by `NeoCardStyle`; the tile's own style is for its
blocks and texts. A tile that cannot be pressed has no shadow, as in
neo_ui, and no arrow; the arrow and the leading block swap sides for
right to left. Its texts merge into the card's one node.

`NeoNotice`'s kind picks the icon block's fill, its ink and its icon,
from the color roles: primary for info, accent for a tip, success,
warning and danger. The icon carries the meaning along with the color,
and the texts stay in the surface's ink whatever the kind, for contrast.
In the classic palette success is the accent, so a tip and a success
part only by their icons. The close button is a 44 square with its own
focus ring, not an icon button, as it sits on the notice's border-less
inside.

## Implementation notes (wizard)

`NeoStepIndicator` numbers its markers, as a wizard's are steps to take,
not a timeline's events, and draws them as `NeoTimeline`'s: a check on
the inverse when done, the accent with a shadow when current, an empty
square when upcoming. Each step takes an equal share of the row, the
marker centered over its title; the line runs under the markers to
their centers, so it meets them whatever room is kept for the current
marker's shadow. A done marker given `onStepTapped` is a button, hovered
or focused in the primary color; the others are not. Each marker is one
node, read as "Step 2 of 4, Title" with its state as the value.

`NeoWizard` keeps no state, like the kit's other controls: it shows
`currentStep` and asks for another through `onStepChanged`. The next
button is the same widget on every step, keyed, so that it keeps the
focus from the keyboard as the steps change and becomes the finish
button on the last. The content fades through an `AnimatedSwitcher`, in
no time when the platform asks for less motion; the old and the new
step lie on each other at the top while they fade.

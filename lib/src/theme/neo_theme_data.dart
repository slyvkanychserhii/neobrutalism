import 'package:flutter/foundation.dart';
import 'package:neobrutalism/src/foundation/neo_colors.dart';
import 'package:neobrutalism/src/foundation/neo_metrics.dart';
import 'package:neobrutalism/src/foundation/neo_motion.dart';
import 'package:neobrutalism/src/foundation/neo_palette.dart';
import 'package:neobrutalism/src/foundation/neo_spacing.dart';
import 'package:neobrutalism/src/foundation/neo_typography.dart';
import 'package:neobrutalism/src/theme/accordion/neo_accordion_style.dart';
import 'package:neobrutalism/src/theme/avatar/neo_avatar_style.dart';
import 'package:neobrutalism/src/theme/badge/neo_badge_style.dart';
import 'package:neobrutalism/src/theme/bar_chart/neo_bar_chart_style.dart';
import 'package:neobrutalism/src/theme/button/neo_button_theme.dart';
import 'package:neobrutalism/src/theme/calendar/neo_calendar_style.dart';
import 'package:neobrutalism/src/theme/card/neo_card_style.dart';
import 'package:neobrutalism/src/theme/card_tile/neo_card_tile_style.dart';
import 'package:neobrutalism/src/theme/checkbox/neo_checkbox_style.dart';
import 'package:neobrutalism/src/theme/chip/neo_chip_style.dart';
import 'package:neobrutalism/src/theme/dialog/neo_dialog_style.dart';
import 'package:neobrutalism/src/theme/divider/neo_divider_style.dart';
import 'package:neobrutalism/src/theme/list/neo_list_group_style.dart';
import 'package:neobrutalism/src/theme/list/neo_list_tile_style.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/navigation_bar/neo_navigation_bar_style.dart';
import 'package:neobrutalism/src/theme/notice/neo_notice_style.dart';
import 'package:neobrutalism/src/theme/progress/neo_progress_style.dart';
import 'package:neobrutalism/src/theme/radio/neo_radio_style.dart';
import 'package:neobrutalism/src/theme/segmented/neo_segmented_control_style.dart';
import 'package:neobrutalism/src/theme/sheet/neo_sheet_style.dart';
import 'package:neobrutalism/src/theme/slider/neo_slider_style.dart';
import 'package:neobrutalism/src/theme/stepper/neo_stepper_style.dart';
import 'package:neobrutalism/src/theme/switch/neo_switch_style.dart';
import 'package:neobrutalism/src/theme/table/neo_table_style.dart';
import 'package:neobrutalism/src/theme/tabs/neo_tab_bar_style.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';
import 'package:neobrutalism/src/theme/time_picker/neo_time_picker_style.dart';
import 'package:neobrutalism/src/theme/timeline/neo_timeline_style.dart';
import 'package:neobrutalism/src/theme/toast/neo_toast_style.dart';
import 'package:neobrutalism/src/theme/tooltip/neo_tooltip_style.dart';
import 'package:neobrutalism/src/theme/top_bar/neo_top_bar_style.dart';
import 'package:neobrutalism/src/theme/wizard/neo_step_indicator_style.dart';

/// Everything that defines the look of the kit: colors, metrics, spacing,
/// typography, motion and component themes.
///
/// Provide it to a subtree with `NeoTheme`, read it with
/// `NeoTheme.of(context)` or `context.neo`.
@immutable
class NeoThemeData with Diagnosticable {
  /// Creates a theme.
  ///
  /// [colors] defaults to a scheme built from [palette] for [brightness].
  /// [typography] defaults to [NeoTypography.standard].
  factory NeoThemeData({
    Brightness brightness = Brightness.light,
    NeoPalette palette = NeoPalette.classic,
    NeoColors? colors,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
    NeoCardStyle card = const NeoCardStyle(),
    NeoChipStyle chip = const NeoChipStyle(),
    NeoBadgeStyle badge = const NeoBadgeStyle(),
    NeoDividerStyle divider = const NeoDividerStyle(),
    NeoCheckboxStyle checkbox = const NeoCheckboxStyle(),
    NeoRadioStyle radio = const NeoRadioStyle(),
    NeoSwitchStyle switchStyle = const NeoSwitchStyle(),
    NeoTextFieldStyle textField = const NeoTextFieldStyle(),
    NeoMenuStyle menu = const NeoMenuStyle(),
    NeoDialogStyle dialog = const NeoDialogStyle(),
    NeoToastStyle toast = const NeoToastStyle(),
    NeoSheetStyle sheet = const NeoSheetStyle(),
    NeoSliderStyle slider = const NeoSliderStyle(),
    NeoSegmentedControlStyle segmentedControl =
        const NeoSegmentedControlStyle(),
    NeoTabBarStyle tabBar = const NeoTabBarStyle(),
    NeoNavigationBarStyle navigationBar = const NeoNavigationBarStyle(),
    NeoTopBarStyle topBar = const NeoTopBarStyle(),
    NeoListTileStyle listTile = const NeoListTileStyle(),
    NeoListGroupStyle listGroup = const NeoListGroupStyle(),
    NeoAvatarStyle avatar = const NeoAvatarStyle(),
    NeoProgressStyle progress = const NeoProgressStyle(),
    NeoAccordionStyle accordion = const NeoAccordionStyle(),
    NeoCalendarStyle calendar = const NeoCalendarStyle(),
    NeoStepperStyle stepper = const NeoStepperStyle(),
    NeoTableStyle table = const NeoTableStyle(),
    NeoBarChartStyle barChart = const NeoBarChartStyle(),
    NeoTimelineStyle timeline = const NeoTimelineStyle(),
    NeoCardTileStyle cardTile = const NeoCardTileStyle(),
    NeoNoticeStyle notice = const NeoNoticeStyle(),
    NeoStepIndicatorStyle stepIndicator = const NeoStepIndicatorStyle(),
    NeoTooltipStyle tooltip = const NeoTooltipStyle(),
    NeoTimePickerStyle timePicker = const NeoTimePickerStyle(),
  }) {
    return NeoThemeData.raw(
      colors:
          colors ??
          switch (brightness) {
            Brightness.light => NeoColors.light(palette),
            Brightness.dark => NeoColors.dark(palette),
          },
      metrics: metrics,
      spacing: spacing,
      typography: typography ?? NeoTypography.standard(),
      motion: motion,
      button: button,
      card: card,
      chip: chip,
      badge: badge,
      divider: divider,
      checkbox: checkbox,
      radio: radio,
      switchStyle: switchStyle,
      textField: textField,
      menu: menu,
      dialog: dialog,
      toast: toast,
      sheet: sheet,
      slider: slider,
      segmentedControl: segmentedControl,
      tabBar: tabBar,
      navigationBar: navigationBar,
      topBar: topBar,
      listTile: listTile,
      listGroup: listGroup,
      avatar: avatar,
      progress: progress,
      accordion: accordion,
      calendar: calendar,
      stepper: stepper,
      table: table,
      barChart: barChart,
      timeline: timeline,
      cardTile: cardTile,
      notice: notice,
      stepIndicator: stepIndicator,
      tooltip: tooltip,
      timePicker: timePicker,
    );
  }

  /// A light theme.
  factory NeoThemeData.light({
    NeoPalette palette = NeoPalette.classic,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
    NeoCardStyle card = const NeoCardStyle(),
    NeoChipStyle chip = const NeoChipStyle(),
    NeoBadgeStyle badge = const NeoBadgeStyle(),
    NeoDividerStyle divider = const NeoDividerStyle(),
    NeoCheckboxStyle checkbox = const NeoCheckboxStyle(),
    NeoRadioStyle radio = const NeoRadioStyle(),
    NeoSwitchStyle switchStyle = const NeoSwitchStyle(),
    NeoTextFieldStyle textField = const NeoTextFieldStyle(),
    NeoMenuStyle menu = const NeoMenuStyle(),
    NeoDialogStyle dialog = const NeoDialogStyle(),
    NeoToastStyle toast = const NeoToastStyle(),
    NeoSheetStyle sheet = const NeoSheetStyle(),
    NeoSliderStyle slider = const NeoSliderStyle(),
    NeoSegmentedControlStyle segmentedControl =
        const NeoSegmentedControlStyle(),
    NeoTabBarStyle tabBar = const NeoTabBarStyle(),
    NeoNavigationBarStyle navigationBar = const NeoNavigationBarStyle(),
    NeoTopBarStyle topBar = const NeoTopBarStyle(),
    NeoListTileStyle listTile = const NeoListTileStyle(),
    NeoListGroupStyle listGroup = const NeoListGroupStyle(),
    NeoAvatarStyle avatar = const NeoAvatarStyle(),
    NeoProgressStyle progress = const NeoProgressStyle(),
    NeoAccordionStyle accordion = const NeoAccordionStyle(),
    NeoCalendarStyle calendar = const NeoCalendarStyle(),
    NeoStepperStyle stepper = const NeoStepperStyle(),
    NeoTableStyle table = const NeoTableStyle(),
    NeoBarChartStyle barChart = const NeoBarChartStyle(),
    NeoTimelineStyle timeline = const NeoTimelineStyle(),
    NeoCardTileStyle cardTile = const NeoCardTileStyle(),
    NeoNoticeStyle notice = const NeoNoticeStyle(),
    NeoStepIndicatorStyle stepIndicator = const NeoStepIndicatorStyle(),
    NeoTooltipStyle tooltip = const NeoTooltipStyle(),
    NeoTimePickerStyle timePicker = const NeoTimePickerStyle(),
  }) => NeoThemeData(
    palette: palette,
    metrics: metrics,
    spacing: spacing,
    typography: typography,
    motion: motion,
    button: button,
    card: card,
    chip: chip,
    badge: badge,
    divider: divider,
    checkbox: checkbox,
    radio: radio,
    switchStyle: switchStyle,
    textField: textField,
    menu: menu,
    dialog: dialog,
    toast: toast,
    sheet: sheet,
    slider: slider,
    segmentedControl: segmentedControl,
    tabBar: tabBar,
    navigationBar: navigationBar,
    topBar: topBar,
    listTile: listTile,
    listGroup: listGroup,
    avatar: avatar,
    progress: progress,
    accordion: accordion,
    calendar: calendar,
    stepper: stepper,
    table: table,
    barChart: barChart,
    timeline: timeline,
    cardTile: cardTile,
    notice: notice,
    stepIndicator: stepIndicator,
    tooltip: tooltip,
    timePicker: timePicker,
  );

  /// A dark theme.
  factory NeoThemeData.dark({
    NeoPalette palette = NeoPalette.classic,
    NeoMetrics metrics = NeoMetrics.classic,
    NeoSpacing spacing = NeoSpacing.defaults,
    NeoTypography? typography,
    NeoMotion motion = NeoMotion.defaults,
    NeoButtonThemeData button = const NeoButtonThemeData(),
    NeoCardStyle card = const NeoCardStyle(),
    NeoChipStyle chip = const NeoChipStyle(),
    NeoBadgeStyle badge = const NeoBadgeStyle(),
    NeoDividerStyle divider = const NeoDividerStyle(),
    NeoCheckboxStyle checkbox = const NeoCheckboxStyle(),
    NeoRadioStyle radio = const NeoRadioStyle(),
    NeoSwitchStyle switchStyle = const NeoSwitchStyle(),
    NeoTextFieldStyle textField = const NeoTextFieldStyle(),
    NeoMenuStyle menu = const NeoMenuStyle(),
    NeoDialogStyle dialog = const NeoDialogStyle(),
    NeoToastStyle toast = const NeoToastStyle(),
    NeoSheetStyle sheet = const NeoSheetStyle(),
    NeoSliderStyle slider = const NeoSliderStyle(),
    NeoSegmentedControlStyle segmentedControl =
        const NeoSegmentedControlStyle(),
    NeoTabBarStyle tabBar = const NeoTabBarStyle(),
    NeoNavigationBarStyle navigationBar = const NeoNavigationBarStyle(),
    NeoTopBarStyle topBar = const NeoTopBarStyle(),
    NeoListTileStyle listTile = const NeoListTileStyle(),
    NeoListGroupStyle listGroup = const NeoListGroupStyle(),
    NeoAvatarStyle avatar = const NeoAvatarStyle(),
    NeoProgressStyle progress = const NeoProgressStyle(),
    NeoAccordionStyle accordion = const NeoAccordionStyle(),
    NeoCalendarStyle calendar = const NeoCalendarStyle(),
    NeoStepperStyle stepper = const NeoStepperStyle(),
    NeoTableStyle table = const NeoTableStyle(),
    NeoBarChartStyle barChart = const NeoBarChartStyle(),
    NeoTimelineStyle timeline = const NeoTimelineStyle(),
    NeoCardTileStyle cardTile = const NeoCardTileStyle(),
    NeoNoticeStyle notice = const NeoNoticeStyle(),
    NeoStepIndicatorStyle stepIndicator = const NeoStepIndicatorStyle(),
    NeoTooltipStyle tooltip = const NeoTooltipStyle(),
    NeoTimePickerStyle timePicker = const NeoTimePickerStyle(),
  }) => NeoThemeData(
    brightness: Brightness.dark,
    palette: palette,
    metrics: metrics,
    spacing: spacing,
    typography: typography,
    motion: motion,
    button: button,
    card: card,
    chip: chip,
    badge: badge,
    divider: divider,
    checkbox: checkbox,
    radio: radio,
    switchStyle: switchStyle,
    textField: textField,
    menu: menu,
    dialog: dialog,
    toast: toast,
    sheet: sheet,
    slider: slider,
    segmentedControl: segmentedControl,
    tabBar: tabBar,
    navigationBar: navigationBar,
    topBar: topBar,
    listTile: listTile,
    listGroup: listGroup,
    avatar: avatar,
    progress: progress,
    accordion: accordion,
    calendar: calendar,
    stepper: stepper,
    table: table,
    barChart: barChart,
    timeline: timeline,
    cardTile: cardTile,
    notice: notice,
    stepIndicator: stepIndicator,
    tooltip: tooltip,
    timePicker: timePicker,
  );

  /// Creates a theme with every part given explicitly.
  const NeoThemeData.raw({
    required this.colors,
    required this.metrics,
    required this.spacing,
    required this.typography,
    required this.motion,
    this.button = const NeoButtonThemeData(),
    this.card = const NeoCardStyle(),
    this.chip = const NeoChipStyle(),
    this.badge = const NeoBadgeStyle(),
    this.divider = const NeoDividerStyle(),
    this.checkbox = const NeoCheckboxStyle(),
    this.radio = const NeoRadioStyle(),
    this.switchStyle = const NeoSwitchStyle(),
    this.textField = const NeoTextFieldStyle(),
    this.menu = const NeoMenuStyle(),
    this.dialog = const NeoDialogStyle(),
    this.toast = const NeoToastStyle(),
    this.sheet = const NeoSheetStyle(),
    this.slider = const NeoSliderStyle(),
    this.segmentedControl = const NeoSegmentedControlStyle(),
    this.tabBar = const NeoTabBarStyle(),
    this.navigationBar = const NeoNavigationBarStyle(),
    this.topBar = const NeoTopBarStyle(),
    this.listTile = const NeoListTileStyle(),
    this.listGroup = const NeoListGroupStyle(),
    this.avatar = const NeoAvatarStyle(),
    this.progress = const NeoProgressStyle(),
    this.accordion = const NeoAccordionStyle(),
    this.calendar = const NeoCalendarStyle(),
    this.stepper = const NeoStepperStyle(),
    this.table = const NeoTableStyle(),
    this.barChart = const NeoBarChartStyle(),
    this.timeline = const NeoTimelineStyle(),
    this.cardTile = const NeoCardTileStyle(),
    this.notice = const NeoNoticeStyle(),
    this.stepIndicator = const NeoStepIndicatorStyle(),
    this.tooltip = const NeoTooltipStyle(),
    this.timePicker = const NeoTimePickerStyle(),
  });

  /// Semantic colors.
  final NeoColors colors;

  /// Stroke, radius, shadow and minimum sizes.
  final NeoMetrics metrics;

  /// Spacing scale.
  final NeoSpacing spacing;

  /// Text styles.
  final NeoTypography typography;

  /// Animation durations and curves.
  final NeoMotion motion;

  /// Theme of `NeoButton`, `NeoIconButton` and `NeoLinkButton`.
  final NeoButtonThemeData button;

  /// Style of `NeoCard`.
  final NeoCardStyle card;

  /// Style of `NeoChip`.
  final NeoChipStyle chip;

  /// Style of `NeoBadge`, for every variant.
  final NeoBadgeStyle badge;

  /// Style of `NeoDivider`.
  final NeoDividerStyle divider;

  /// Style of `NeoCheckbox`.
  final NeoCheckboxStyle checkbox;

  /// Style of `NeoRadio`.
  final NeoRadioStyle radio;

  /// Style of `NeoSwitch` (`switch` is a Dart keyword).
  final NeoSwitchStyle switchStyle;

  /// Style of `NeoTextField`.
  final NeoTextFieldStyle textField;

  /// Default style of menus, such as the list of a `NeoSelect`.
  final NeoMenuStyle menu;

  /// Default style of dialogs (`NeoDialog`).
  final NeoDialogStyle dialog;

  /// Default style of toasts (`NeoToast`), for every kind.
  final NeoToastStyle toast;

  /// Default style of bottom sheets (`NeoBottomSheet`).
  final NeoSheetStyle sheet;

  /// Default style of sliders (`NeoSlider`).
  final NeoSliderStyle slider;

  /// Default style of segmented controls (`NeoSegmentedControl`).
  final NeoSegmentedControlStyle segmentedControl;

  /// Default style of `NeoTabBar`.
  final NeoTabBarStyle tabBar;

  /// Default style of `NeoNavigationBar`.
  final NeoNavigationBarStyle navigationBar;

  /// Default style of `NeoTopBar`.
  final NeoTopBarStyle topBar;

  /// Default style of `NeoListTile`.
  final NeoListTileStyle listTile;

  /// Default style of `NeoListGroup`.
  final NeoListGroupStyle listGroup;

  /// Default style of `NeoAvatar`.
  final NeoAvatarStyle avatar;

  /// Default style of `NeoProgressBar`, `NeoStepsProgress` and `NeoSpinner`.
  final NeoProgressStyle progress;

  /// Default style of `NeoAccordion`.
  final NeoAccordionStyle accordion;

  /// Default style of `NeoCalendar`.
  final NeoCalendarStyle calendar;

  /// Default style of `NeoStepper`.
  final NeoStepperStyle stepper;

  /// Default style of `NeoTable`.
  final NeoTableStyle table;

  /// Default style of `NeoBarChart`.
  final NeoBarChartStyle barChart;

  /// Default style of `NeoTimeline`.
  final NeoTimelineStyle timeline;

  /// Default style of `NeoCardTile`.
  final NeoCardTileStyle cardTile;

  /// Default style of `NeoNotice`.
  final NeoNoticeStyle notice;

  /// Default style of `NeoStepIndicator` and `NeoWizard`.
  final NeoStepIndicatorStyle stepIndicator;

  /// Default style of `NeoTooltip`.
  final NeoTooltipStyle tooltip;

  /// Default style of the time and duration pickers' wheels.
  final NeoTimePickerStyle timePicker;

  /// Whether the theme is light or dark.
  Brightness get brightness => colors.brightness;

  /// Whether this is a dark theme.
  bool get isDark => colors.isDark;

  /// Returns a copy with the given parts replaced.
  NeoThemeData copyWith({
    NeoColors? colors,
    NeoMetrics? metrics,
    NeoSpacing? spacing,
    NeoTypography? typography,
    NeoMotion? motion,
    NeoButtonThemeData? button,
    NeoCardStyle? card,
    NeoChipStyle? chip,
    NeoBadgeStyle? badge,
    NeoDividerStyle? divider,
    NeoCheckboxStyle? checkbox,
    NeoRadioStyle? radio,
    NeoSwitchStyle? switchStyle,
    NeoTextFieldStyle? textField,
    NeoMenuStyle? menu,
    NeoDialogStyle? dialog,
    NeoToastStyle? toast,
    NeoSheetStyle? sheet,
    NeoSliderStyle? slider,
    NeoSegmentedControlStyle? segmentedControl,
    NeoTabBarStyle? tabBar,
    NeoNavigationBarStyle? navigationBar,
    NeoTopBarStyle? topBar,
    NeoListTileStyle? listTile,
    NeoListGroupStyle? listGroup,
    NeoAvatarStyle? avatar,
    NeoProgressStyle? progress,
    NeoAccordionStyle? accordion,
    NeoCalendarStyle? calendar,
    NeoStepperStyle? stepper,
    NeoTableStyle? table,
    NeoBarChartStyle? barChart,
    NeoTimelineStyle? timeline,
    NeoCardTileStyle? cardTile,
    NeoNoticeStyle? notice,
    NeoStepIndicatorStyle? stepIndicator,
    NeoTooltipStyle? tooltip,
    NeoTimePickerStyle? timePicker,
  }) {
    return NeoThemeData.raw(
      colors: colors ?? this.colors,
      metrics: metrics ?? this.metrics,
      spacing: spacing ?? this.spacing,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
      button: button ?? this.button,
      card: card ?? this.card,
      chip: chip ?? this.chip,
      badge: badge ?? this.badge,
      divider: divider ?? this.divider,
      checkbox: checkbox ?? this.checkbox,
      radio: radio ?? this.radio,
      switchStyle: switchStyle ?? this.switchStyle,
      textField: textField ?? this.textField,
      menu: menu ?? this.menu,
      dialog: dialog ?? this.dialog,
      toast: toast ?? this.toast,
      sheet: sheet ?? this.sheet,
      slider: slider ?? this.slider,
      segmentedControl: segmentedControl ?? this.segmentedControl,
      tabBar: tabBar ?? this.tabBar,
      navigationBar: navigationBar ?? this.navigationBar,
      topBar: topBar ?? this.topBar,
      listTile: listTile ?? this.listTile,
      listGroup: listGroup ?? this.listGroup,
      avatar: avatar ?? this.avatar,
      progress: progress ?? this.progress,
      accordion: accordion ?? this.accordion,
      calendar: calendar ?? this.calendar,
      stepper: stepper ?? this.stepper,
      table: table ?? this.table,
      barChart: barChart ?? this.barChart,
      timeline: timeline ?? this.timeline,
      cardTile: cardTile ?? this.cardTile,
      notice: notice ?? this.notice,
      stepIndicator: stepIndicator ?? this.stepIndicator,
      tooltip: tooltip ?? this.tooltip,
      timePicker: timePicker ?? this.timePicker,
    );
  }

  /// Linearly interpolates between two themes.
  static NeoThemeData lerp(NeoThemeData a, NeoThemeData b, double t) {
    if (identical(a, b)) return a;
    return NeoThemeData.raw(
      colors: NeoColors.lerp(a.colors, b.colors, t),
      metrics: NeoMetrics.lerp(a.metrics, b.metrics, t),
      spacing: NeoSpacing.lerp(a.spacing, b.spacing, t),
      typography: NeoTypography.lerp(a.typography, b.typography, t),
      motion: NeoMotion.lerp(a.motion, b.motion, t),
      button: NeoButtonThemeData.lerp(a.button, b.button, t),
      card: NeoCardStyle.lerp(a.card, b.card, t)!,
      chip: NeoChipStyle.lerp(a.chip, b.chip, t)!,
      badge: NeoBadgeStyle.lerp(a.badge, b.badge, t)!,
      divider: NeoDividerStyle.lerp(a.divider, b.divider, t)!,
      checkbox: NeoCheckboxStyle.lerp(a.checkbox, b.checkbox, t)!,
      radio: NeoRadioStyle.lerp(a.radio, b.radio, t)!,
      switchStyle: NeoSwitchStyle.lerp(a.switchStyle, b.switchStyle, t)!,
      textField: NeoTextFieldStyle.lerp(a.textField, b.textField, t)!,
      menu: NeoMenuStyle.lerp(a.menu, b.menu, t)!,
      dialog: NeoDialogStyle.lerp(a.dialog, b.dialog, t)!,
      toast: NeoToastStyle.lerp(a.toast, b.toast, t)!,
      sheet: NeoSheetStyle.lerp(a.sheet, b.sheet, t)!,
      slider: NeoSliderStyle.lerp(a.slider, b.slider, t)!,
      segmentedControl: NeoSegmentedControlStyle.lerp(
        a.segmentedControl,
        b.segmentedControl,
        t,
      )!,
      tabBar: NeoTabBarStyle.lerp(a.tabBar, b.tabBar, t)!,
      navigationBar: NeoNavigationBarStyle.lerp(
        a.navigationBar,
        b.navigationBar,
        t,
      )!,
      topBar: NeoTopBarStyle.lerp(a.topBar, b.topBar, t)!,
      listTile: NeoListTileStyle.lerp(a.listTile, b.listTile, t)!,
      listGroup: NeoListGroupStyle.lerp(a.listGroup, b.listGroup, t)!,
      avatar: NeoAvatarStyle.lerp(a.avatar, b.avatar, t)!,
      progress: NeoProgressStyle.lerp(a.progress, b.progress, t)!,
      accordion: NeoAccordionStyle.lerp(a.accordion, b.accordion, t)!,
      calendar: NeoCalendarStyle.lerp(a.calendar, b.calendar, t)!,
      stepper: NeoStepperStyle.lerp(a.stepper, b.stepper, t)!,
      table: NeoTableStyle.lerp(a.table, b.table, t)!,
      barChart: NeoBarChartStyle.lerp(a.barChart, b.barChart, t)!,
      timeline: NeoTimelineStyle.lerp(a.timeline, b.timeline, t)!,
      cardTile: NeoCardTileStyle.lerp(a.cardTile, b.cardTile, t)!,
      notice: NeoNoticeStyle.lerp(a.notice, b.notice, t)!,
      stepIndicator: NeoStepIndicatorStyle.lerp(
        a.stepIndicator,
        b.stepIndicator,
        t,
      )!,
      tooltip: NeoTooltipStyle.lerp(a.tooltip, b.tooltip, t)!,
      timePicker: NeoTimePickerStyle.lerp(a.timePicker, b.timePicker, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoThemeData &&
        other.colors == colors &&
        other.metrics == metrics &&
        other.spacing == spacing &&
        other.typography == typography &&
        other.motion == motion &&
        other.button == button &&
        other.card == card &&
        other.chip == chip &&
        other.badge == badge &&
        other.divider == divider &&
        other.checkbox == checkbox &&
        other.radio == radio &&
        other.switchStyle == switchStyle &&
        other.textField == textField &&
        other.menu == menu &&
        other.dialog == dialog &&
        other.toast == toast &&
        other.sheet == sheet &&
        other.slider == slider &&
        other.segmentedControl == segmentedControl &&
        other.tabBar == tabBar &&
        other.navigationBar == navigationBar &&
        other.topBar == topBar &&
        other.listTile == listTile &&
        other.listGroup == listGroup &&
        other.avatar == avatar &&
        other.progress == progress &&
        other.accordion == accordion &&
        other.calendar == calendar &&
        other.stepper == stepper &&
        other.table == table &&
        other.barChart == barChart &&
        other.timeline == timeline &&
        other.cardTile == cardTile &&
        other.notice == notice &&
        other.stepIndicator == stepIndicator &&
        other.tooltip == tooltip &&
        other.timePicker == timePicker;
  }

  @override
  int get hashCode => Object.hashAll([
    colors,
    metrics,
    spacing,
    typography,
    motion,
    button,
    card,
    chip,
    badge,
    divider,
    checkbox,
    radio,
    switchStyle,
    textField,
    menu,
    dialog,
    toast,
    sheet,
    slider,
    segmentedControl,
    tabBar,
    navigationBar,
    topBar,
    listTile,
    listGroup,
    avatar,
    progress,
    accordion,
    calendar,
    stepper,
    table,
    barChart,
    timeline,
    cardTile,
    notice,
    stepIndicator,
    tooltip,
    timePicker,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NeoColors>('colors', colors))
      ..add(DiagnosticsProperty<NeoMetrics>('metrics', metrics))
      ..add(DiagnosticsProperty<NeoSpacing>('spacing', spacing))
      ..add(DiagnosticsProperty<NeoTypography>('typography', typography))
      ..add(DiagnosticsProperty<NeoMotion>('motion', motion))
      ..add(DiagnosticsProperty<NeoButtonThemeData>('button', button))
      ..add(DiagnosticsProperty<NeoCardStyle>('card', card))
      ..add(DiagnosticsProperty<NeoChipStyle>('chip', chip))
      ..add(DiagnosticsProperty<NeoBadgeStyle>('badge', badge))
      ..add(DiagnosticsProperty<NeoDividerStyle>('divider', divider))
      ..add(DiagnosticsProperty<NeoCheckboxStyle>('checkbox', checkbox))
      ..add(DiagnosticsProperty<NeoRadioStyle>('radio', radio))
      ..add(DiagnosticsProperty<NeoSwitchStyle>('switchStyle', switchStyle))
      ..add(DiagnosticsProperty<NeoTextFieldStyle>('textField', textField))
      ..add(DiagnosticsProperty<NeoMenuStyle>('menu', menu))
      ..add(DiagnosticsProperty<NeoDialogStyle>('dialog', dialog))
      ..add(DiagnosticsProperty<NeoToastStyle>('toast', toast))
      ..add(DiagnosticsProperty<NeoSheetStyle>('sheet', sheet))
      ..add(DiagnosticsProperty<NeoSliderStyle>('slider', slider))
      ..add(
        DiagnosticsProperty<NeoSegmentedControlStyle>(
          'segmentedControl',
          segmentedControl,
        ),
      )
      ..add(DiagnosticsProperty<NeoTabBarStyle>('tabBar', tabBar))
      ..add(
        DiagnosticsProperty<NeoNavigationBarStyle>(
          'navigationBar',
          navigationBar,
        ),
      )
      ..add(DiagnosticsProperty<NeoTopBarStyle>('topBar', topBar))
      ..add(DiagnosticsProperty<NeoListTileStyle>('listTile', listTile))
      ..add(DiagnosticsProperty<NeoListGroupStyle>('listGroup', listGroup))
      ..add(DiagnosticsProperty<NeoAvatarStyle>('avatar', avatar))
      ..add(DiagnosticsProperty<NeoProgressStyle>('progress', progress))
      ..add(DiagnosticsProperty<NeoAccordionStyle>('accordion', accordion))
      ..add(DiagnosticsProperty<NeoCalendarStyle>('calendar', calendar))
      ..add(DiagnosticsProperty<NeoStepperStyle>('stepper', stepper))
      ..add(DiagnosticsProperty<NeoTableStyle>('table', table))
      ..add(DiagnosticsProperty<NeoBarChartStyle>('barChart', barChart))
      ..add(DiagnosticsProperty<NeoTimelineStyle>('timeline', timeline))
      ..add(DiagnosticsProperty<NeoCardTileStyle>('cardTile', cardTile))
      ..add(DiagnosticsProperty<NeoNoticeStyle>('notice', notice))
      ..add(
        DiagnosticsProperty<NeoStepIndicatorStyle>(
          'stepIndicator',
          stepIndicator,
        ),
      )
      ..add(DiagnosticsProperty<NeoTooltipStyle>('tooltip', tooltip))
      ..add(DiagnosticsProperty<NeoTimePickerStyle>('timePicker', timePicker));
  }
}

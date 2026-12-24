import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  final a = NeoThemeData.light();
  final b = NeoThemeData.raw(
    colors: NeoColors.dark(),
    metrics: const NeoMetrics(radius: 8),
    spacing: NeoSpacing.defaults.scale(2),
    typography: NeoTypography.standard(package: null),
    motion: const NeoMotion(standard: Duration(seconds: 1)),
    button: const NeoButtonThemeData(style: NeoButtonStyle(radius: 4)),
    card: const NeoCardStyle(radius: 5),
    chip: const NeoChipStyle(radius: 6),
    badge: const NeoBadgeStyle(radius: 7),
    divider: const NeoDividerStyle(thickness: 8),
    checkbox: const NeoCheckboxStyle(size: 9),
    radio: const NeoRadioStyle(size: 10),
    switchStyle: const NeoSwitchStyle(width: 11),
    textField: const NeoTextFieldStyle(minHeight: 12),
    menu: const NeoMenuStyle(maxHeight: 13),
    dialog: const NeoDialogStyle(maxWidth: 14),
    toast: const NeoToastStyle(maxWidth: 15),
    sheet: const NeoSheetStyle(maxWidth: 16),
    slider: const NeoSliderStyle(thumbSize: 17),
    segmentedControl: const NeoSegmentedControlStyle(height: 18),
    tabBar: const NeoTabBarStyle(minHeight: 19),
    navigationBar: const NeoNavigationBarStyle(itemMinHeight: 21),
    topBar: const NeoTopBarStyle(minHeight: 22),
    listTile: const NeoListTileStyle(padding: EdgeInsets.all(23)),
    listGroup: const NeoListGroupStyle(titleGap: 24),
    avatar: const NeoAvatarStyle(borderWidth: 25),
    progress: const NeoProgressStyle(height: 26),
    accordion: const NeoAccordionStyle(gap: 27),
    tooltip: const NeoTooltipStyle(margin: 28),
    timePicker: const NeoTimePickerStyle(itemExtent: 29),
    calendar: const NeoCalendarStyle(gap: 30),
    stepper: const NeoStepperStyle(gap: 31),
    table: const NeoTableStyle(minRowHeight: 32),
    barChart: const NeoBarChartStyle(barSpacing: 33),
    timeline: const NeoTimelineStyle(gap: 34),
    cardTile: const NeoCardTileStyle(leadingWidth: 35),
    notice: const NeoNoticeStyle(gap: 36),
    stepIndicator: const NeoStepIndicatorStyle(titleGap: 37),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      colors: b.colors,
      metrics: b.metrics,
      spacing: b.spacing,
      typography: b.typography,
      motion: b.motion,
      button: b.button,
      card: b.card,
      chip: b.chip,
      badge: b.badge,
      divider: b.divider,
      checkbox: b.checkbox,
      radio: b.radio,
      switchStyle: b.switchStyle,
      textField: b.textField,
      menu: b.menu,
      dialog: b.dialog,
      toast: b.toast,
      sheet: b.sheet,
      slider: b.slider,
      segmentedControl: b.segmentedControl,
      tabBar: b.tabBar,
      navigationBar: b.navigationBar,
      topBar: b.topBar,
      listTile: b.listTile,
      listGroup: b.listGroup,
      avatar: b.avatar,
      progress: b.progress,
      accordion: b.accordion,
      tooltip: b.tooltip,
      timePicker: b.timePicker,
      calendar: b.calendar,
      stepper: b.stepper,
      table: b.table,
      barChart: b.barChart,
      timeline: b.timeline,
      cardTile: b.cardTile,
      notice: b.notice,
      stepIndicator: b.stepIndicator,
    ),
    withField: {
      'colors': () => a.copyWith(colors: b.colors),
      'metrics': () => a.copyWith(metrics: b.metrics),
      'spacing': () => a.copyWith(spacing: b.spacing),
      'typography': () => a.copyWith(typography: b.typography),
      'motion': () => a.copyWith(motion: b.motion),
      'button': () => a.copyWith(button: b.button),
      'card': () => a.copyWith(card: b.card),
      'chip': () => a.copyWith(chip: b.chip),
      'badge': () => a.copyWith(badge: b.badge),
      'divider': () => a.copyWith(divider: b.divider),
      'checkbox': () => a.copyWith(checkbox: b.checkbox),
      'radio': () => a.copyWith(radio: b.radio),
      'switchStyle': () => a.copyWith(switchStyle: b.switchStyle),
      'textField': () => a.copyWith(textField: b.textField),
      'menu': () => a.copyWith(menu: b.menu),
      'dialog': () => a.copyWith(dialog: b.dialog),
      'toast': () => a.copyWith(toast: b.toast),
      'sheet': () => a.copyWith(sheet: b.sheet),
      'slider': () => a.copyWith(slider: b.slider),
      'segmentedControl': () =>
          a.copyWith(segmentedControl: b.segmentedControl),
      'tabBar': () => a.copyWith(tabBar: b.tabBar),
      'navigationBar': () => a.copyWith(navigationBar: b.navigationBar),
      'topBar': () => a.copyWith(topBar: b.topBar),
      'listTile': () => a.copyWith(listTile: b.listTile),
      'listGroup': () => a.copyWith(listGroup: b.listGroup),
      'avatar': () => a.copyWith(avatar: b.avatar),
      'progress': () => a.copyWith(progress: b.progress),
      'accordion': () => a.copyWith(accordion: b.accordion),
      'tooltip': () => a.copyWith(tooltip: b.tooltip),
      'timePicker': () => a.copyWith(timePicker: b.timePicker),
      'calendar': () => a.copyWith(calendar: b.calendar),
      'stepper': () => a.copyWith(stepper: b.stepper),
      'table': () => a.copyWith(table: b.table),
      'barChart': () => a.copyWith(barChart: b.barChart),
      'timeline': () => a.copyWith(timeline: b.timeline),
      'cardTile': () => a.copyWith(cardTile: b.cardTile),
      'notice': () => a.copyWith(notice: b.notice),
      'stepIndicator': () => a.copyWith(stepIndicator: b.stepIndicator),
    },
    lerp: NeoThemeData.lerp,
  );

  group('factories', () {
    test('light and dark build the matching color scheme', () {
      expect(NeoThemeData.light().colors, NeoColors.light());
      expect(NeoThemeData.dark().colors, NeoColors.dark());
      expect(NeoThemeData.dark().isDark, isTrue);
      expect(NeoThemeData.light().brightness, Brightness.light);
    });

    test('equal arguments give equal themes', () {
      expect(NeoThemeData.light(), NeoThemeData.light());
      expect(NeoThemeData.light().hashCode, NeoThemeData.light().hashCode);
    });

    test('palette, metrics and typography are passed through', () {
      const palette = NeoPalette(accent: Color(0xFFFF00AA));
      const metrics = NeoMetrics(radius: 6);
      final theme = NeoThemeData.dark(palette: palette, metrics: metrics);
      expect(theme.colors.accent, palette.accent);
      expect(theme.metrics, metrics);
    });

    test('explicit colors win over palette and brightness', () {
      final colors = NeoColors.dark();
      expect(NeoThemeData(colors: colors).colors, colors);
    });
  });
}

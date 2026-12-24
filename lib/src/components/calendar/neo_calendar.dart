import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_icon_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/calendar/neo_calendar_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// The names and formats of a calendar, English by default.
///
/// Pass the names of another language; for another order of the parts of
/// a date, extend it and override [formatDate], [formatFullDate] and
/// [formatMonthYear].
@immutable
class NeoCalendarLabels {
  /// Creates a calendar's names.
  const NeoCalendarLabels({
    this.monthNames = const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    this.weekdayNames = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    this.weekdayShortNames = const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    this.firstDayOfWeek = DateTime.monday,
    this.previousMonth = 'Previous month',
    this.nextMonth = 'Next month',
    this.close = 'Close',
  }) : assert(
         firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday,
         'firstDayOfWeek is a DateTime weekday, from monday to sunday.',
       );

  /// The months' names, from January.
  final List<String> monthNames;

  /// The weekdays' names, from Monday.
  final List<String> weekdayNames;

  /// The weekdays' short names over the days, from Monday.
  final List<String> weekdayShortNames;

  /// The weekday the weeks start on, as [DateTime.weekday]:
  /// [DateTime.monday] by default, [DateTime.sunday] as in the US.
  final int firstDayOfWeek;

  /// Label, for screen readers, of the button to the previous month.
  final String previousMonth;

  /// Label, for screen readers, of the button to the next month.
  final String nextMonth;

  /// Label, for screen readers, of the button that closes a date picker.
  final String close;

  /// The month and year over the days: "March 2026".
  String formatMonthYear(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.year}';

  /// A date, as in a date field: "March 5, 2026".
  String formatDate(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.day}, ${date.year}';

  /// A date with its weekday, read for a day: "Thursday, March 5, 2026".
  String formatFullDate(DateTime date) =>
      '${weekdayNames[date.weekday - 1]}, ${formatDate(date)}';
}

/// The day of [date], at midnight.
DateTime neoDateOnly(DateTime date) =>
    DateTime(date.year, date.month, date.day);

int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

/// A month of days to choose one from, as neo_ui's calendar: the month
/// over a grid of its days under the weekdays' names, with buttons to the
/// months before and after.
///
/// The chosen day, [value], is in the accent with a border; today is
/// framed and underlined. Days before [firstDate] or after [lastDate]
/// cannot be chosen, nor shown months past them. A tap on a day calls
/// [onChanged] with it, at midnight; a null [onChanged] disables the
/// days. It shows the month of [value], else of [initialMonth], else of
/// today, and keeps the month the user turns to.
///
/// The days take the focus as one: Tab comes to the chosen day (or
/// today, or the first one), the arrow keys move across and down, also to
/// the months around, Page Up and Page Down by a month, and Enter or
/// Space chooses. Screen readers read each day's full date. The names
/// come from [labels].
class NeoCalendar extends StatefulWidget {
  /// Creates a calendar.
  const NeoCalendar({
    required this.value,
    required this.onChanged,
    super.key,
    this.firstDate,
    this.lastDate,
    this.initialMonth,
    this.today,
    this.labels = const NeoCalendarLabels(),
    this.autofocus = false,
    this.style,
  });

  /// The chosen day; null for none.
  final DateTime? value;

  /// Called with the day chosen; null disables the days.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen; null for no limit.
  final DateTime? firstDate;

  /// The last day that can be chosen; null for no limit.
  final DateTime? lastDate;

  /// A day of the month to show first, when there is no [value].
  final DateTime? initialMonth;

  /// Today; null for the day now. Mainly for tests.
  final DateTime? today;

  /// The calendar's names.
  final NeoCalendarLabels labels;

  /// Whether the days take the focus when first built.
  final bool autofocus;

  /// Overrides the theme's calendar style.
  final NeoCalendarStyle? style;

  @override
  State<NeoCalendar> createState() => _NeoCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _MoveIntent extends Intent {
  const _MoveIntent({this.days = 0, this.months = 0});

  final int days;
  final int months;
}

class _NeoCalendarState extends State<NeoCalendar> {
  late DateTime _month = _clampMonth(_monthOf(_start));
  DateTime? _anchor;
  final List<FocusNode> _nodes = [
    for (var d = 1; d <= 31; d++) FocusNode(debugLabel: 'Day $d'),
  ];

  DateTime get _today => neoDateOnly(widget.today ?? DateTime.now());

  DateTime get _start => widget.value ?? widget.initialMonth ?? _today;

  DateTime? get _first =>
      widget.firstDate == null ? null : neoDateOnly(widget.firstDate!);

  DateTime? get _last =>
      widget.lastDate == null ? null : neoDateOnly(widget.lastDate!);

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  DateTime _clampMonth(DateTime month) {
    final first = _first;
    final last = _last;
    if (last != null && month.isAfter(_monthOf(last))) return _monthOf(last);
    if (first != null && month.isBefore(_monthOf(first))) {
      return _monthOf(first);
    }
    return month;
  }

  bool _canChoose(DateTime day) {
    final first = _first;
    final last = _last;
    return widget.onChanged != null &&
        (first == null || !day.isBefore(first)) &&
        (last == null || !day.isAfter(last));
  }

  bool get _canGoBack {
    final first = _first;
    return first == null || _month.isAfter(_monthOf(first));
  }

  bool get _canGoOn {
    final last = _last;
    return last == null || _month.isBefore(_monthOf(last));
  }

  @override
  void didUpdateWidget(NeoCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    if (value != null && value != oldWidget.value) {
      _month = _monthOf(value);
    }
    _month = _clampMonth(_month);
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _turn(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  // The day that takes the focus in this month: the last focused, the
  // chosen one, today, or the first that can be chosen.
  DateTime? _focusDay() {
    bool here(DateTime? day) =>
        day != null &&
        day.year == _month.year &&
        day.month == _month.month &&
        _canChoose(day);
    final value = widget.value == null ? null : neoDateOnly(widget.value!);
    for (final day in [_anchor, value, _today]) {
      if (here(day)) return day;
    }
    for (var d = 1; d <= _daysIn(_month.year, _month.month); d++) {
      final day = DateTime(_month.year, _month.month, d);
      if (_canChoose(day)) return day;
    }
    return null;
  }

  void _move(_MoveIntent intent) {
    final from = _focusDay();
    if (from == null) return;
    // By months: the same day, or the last of a shorter month.
    final month = DateTime(from.year, from.month + intent.months);
    var to = DateTime(
      month.year,
      month.month,
      math.min(from.day, _daysIn(month.year, month.month)),
    );
    to = DateTime(to.year, to.month, to.day + intent.days);
    if (!_canChoose(to)) {
      final first = _first;
      final last = _last;
      if (first != null && to.isBefore(first)) to = first;
      if (last != null && to.isAfter(last)) to = last;
      if (!_canChoose(to)) return;
    }
    setState(() {
      _anchor = to;
      _month = _monthOf(to);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[to.day - 1].requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoCalendarStyle>([
      widget.style,
      neo.calendar,
      neoCalendarDefaults(neo),
    ]);
    final labels = widget.labels;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final gap = layers.value((s) => s.gap);
    final spacing = layers.value((s) => s.daySpacing);
    final focusDay = _focusDay();
    final first = widget.labels.firstDayOfWeek;
    final offset = (DateTime(_month.year, _month.month).weekday - first) % 7;
    final days = _daysIn(_month.year, _month.month);
    final weeks = ((offset + days) / 7).ceil();
    final value = widget.value == null ? null : neoDateOnly(widget.value!);
    final today = _today;

    Widget day(int index) {
      final d = index - offset + 1;
      if (d < 1 || d > days) return const SizedBox.shrink();
      final date = DateTime(_month.year, _month.month, d);
      final node = _nodes[d - 1]..skipTraversal = date != focusDay;
      return _Day(
        date: date,
        label: labels.formatFullDate(date),
        node: node,
        autofocus: widget.autofocus && date == focusDay,
        chosen: date == value,
        today: date == today,
        onPressed: _canChoose(date)
            ? () {
                _anchor = date;
                widget.onChanged!(date);
              }
            : null,
        onFocus: () => setState(() => _anchor = date),
        style: layers,
      );
    }

    // Tab goes through the header's buttons, then to the days.
    return FocusTraversalGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NeoIconButton(
                icon: Icon(rtl ? NeoIcons.chevronRight : NeoIcons.chevronLeft),
                semanticLabel: labels.previousMonth,
                onPressed: _canGoBack ? () => _turn(-1) : null,
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    labels.formatMonthYear(_month).toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: layers
                        .value((s) => s.headerStyle)
                        .copyWith(color: layers.value((s) => s.headerColor)),
                  ),
                ),
              ),
              NeoIconButton(
                icon: Icon(rtl ? NeoIcons.chevronLeft : NeoIcons.chevronRight),
                semanticLabel: labels.nextMonth,
                onPressed: _canGoOn ? () => _turn(1) : null,
              ),
            ],
          ),
          SizedBox(height: gap),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  Expanded(
                    child: Text(
                      labels.weekdayShortNames[(first - 1 + i) % 7]
                          .toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: layers
                          .value((s) => s.weekdayStyle)
                          .copyWith(color: layers.value((s) => s.weekdayColor)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: gap / 2),
          Shortcuts(
            shortcuts: {
              const SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(
                days: rtl ? 1 : -1,
              ),
              const SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(
                days: rtl ? -1 : 1,
              ),
              const SingleActivator(LogicalKeyboardKey.arrowUp):
                  const _MoveIntent(days: -7),
              const SingleActivator(LogicalKeyboardKey.arrowDown):
                  const _MoveIntent(days: 7),
              const SingleActivator(LogicalKeyboardKey.pageUp):
                  const _MoveIntent(months: -1),
              const SingleActivator(LogicalKeyboardKey.pageDown):
                  const _MoveIntent(months: 1),
            },
            child: Actions(
              actions: {
                _MoveIntent: CallbackAction<_MoveIntent>(
                  onInvoke: (intent) {
                    _move(intent);
                    return null;
                  },
                ),
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var w = 0; w < weeks; w++) ...[
                    if (w > 0) SizedBox(height: spacing),
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++) ...[
                          if (i > 0) SizedBox(width: spacing),
                          Expanded(child: day(w * 7 + i)),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.label,
    required this.node,
    required this.autofocus,
    required this.chosen,
    required this.today,
    required this.onPressed,
    required this.onFocus,
    required this.style,
  });

  final DateTime date;
  final String label;
  final FocusNode node;
  final bool autofocus;
  final bool chosen;
  final bool today;
  final VoidCallback? onPressed;
  final VoidCallback onFocus;
  final NeoStyleLayers<NeoCalendarStyle> style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final metrics = neo.metrics;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (focused) onFocus();
      },
      child: NeoInteraction(
        focusNode: node,
        autofocus: autofocus,
        onPressed: onPressed,
        selected: chosen,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states) {
          final border = style.resolve((s) => s.dayBorderColor, states);
          final framed = border.a > 0;
          final foreground = style.resolve((s) => s.dayForegroundColor, states);
          final width = style.value((s) => s.dayBorderWidth);
          final bold = chosen || today;
          return Stack(
            fit: StackFit.passthrough,
            children: [
              Container(
                constraints: BoxConstraints(
                  minHeight: style.value((s) => s.dayMinHeight),
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.resolve((s) => s.dayColor, states),
                  border: framed || today
                      ? Border.all(
                          color: framed
                              ? border
                              : style.value((s) => s.todayBorderColor),
                          width: width,
                        )
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.4),
                  style: style
                      .value((s) => s.dayTextStyle)
                      .copyWith(
                        color: foreground,
                        fontWeight: bold ? FontWeight.w800 : null,
                        fontVariations: bold
                            ? const [FontVariation.weight(800)]
                            : null,
                        decoration: today && !chosen
                            ? TextDecoration.underline
                            : null,
                        decorationColor: foreground,
                        decorationThickness: 2,
                      ),
                ),
              ),
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(
                      math.max(0, width) + metrics.focusRingGap / 2,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: chosen
                              ? foreground
                              : style.value((s) => s.focusColor),
                          width: metrics.focusRingWidth,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The built-in calendar style for [neo]: neo_ui's, the chosen day in the
/// accent with a border, hovered or pressed days framed.
@visibleForTesting
NeoCalendarStyle neoCalendarDefaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final t = neo.typography;
  const clear = Color(0x00000000);
  return NeoCalendarStyle(
    dayColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: clear,
      WidgetState.selected: c.accent,
      WidgetState.any: clear,
    }),
    dayForegroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onAccent,
      WidgetState.any: c.onBackground,
    }),
    dayBorderColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: clear,
      WidgetState.selected | WidgetState.hovered | WidgetState.pressed:
          c.border,
      WidgetState.any: clear,
    }),
    todayBorderColor: c.border,
    dayBorderWidth: m.borderWidth,
    focusColor: c.focus,
    dayTextStyle: t.bodyStrong,
    dayMinHeight: m.minTapTarget,
    daySpacing: neo.spacing.xxs,
    weekdayColor: c.onSurfaceMuted,
    weekdayStyle: t.label,
    headerColor: c.onBackground,
    headerStyle: t.title,
    gap: neo.spacing.sm,
  );
}

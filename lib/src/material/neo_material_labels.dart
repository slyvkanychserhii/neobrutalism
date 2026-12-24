// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'package:flutter/material.dart';
import 'package:neobrutalism/src/components/calendar/neo_calendar.dart';

/// A calendar's words from the app's [MaterialLocalizations], in its
/// language: the month and the dates as Material's date picker writes
/// them, the weekdays' narrow names, the first day of the week and the
/// buttons' names.
///
/// ```dart
/// NeoDateField(labels: NeoMaterialCalendarLabels.of(context), ...)
/// ```
class NeoMaterialCalendarLabels extends NeoCalendarLabels {
  /// Creates the words from [localizations].
  NeoMaterialCalendarLabels(this.localizations)
    : super(
        weekdayShortNames: [
          // Material's start on Sunday; the kit's on Monday.
          for (var i = 1; i <= 7; i++) localizations.narrowWeekdays[i % 7],
        ],
        firstDayOfWeek: localizations.firstDayOfWeekIndex == 0
            ? DateTime.sunday
            : localizations.firstDayOfWeekIndex,
        previousMonth: localizations.previousMonthTooltip,
        nextMonth: localizations.nextMonthTooltip,
        close: localizations.closeButtonLabel,
      );

  /// The words from the [MaterialLocalizations] above [context].
  factory NeoMaterialCalendarLabels.of(BuildContext context) =>
      NeoMaterialCalendarLabels(MaterialLocalizations.of(context));

  /// Where the words come from.
  final MaterialLocalizations localizations;

  @override
  String formatMonthYear(DateTime date) => localizations.formatMonthYear(date);

  @override
  String formatDate(DateTime date) => localizations.formatMediumDate(date);

  @override
  String formatFullDate(DateTime date) => localizations.formatFullDate(date);
}

import 'package:flutter/foundation.dart';

/// A unit of a time or a duration that a picker shows a wheel for.
enum NeoTimeUnit {
  /// Hours.
  hours,

  /// Minutes.
  minutes,

  /// Seconds.
  seconds,
}

/// A time of day, from 00:00:00 to 23:59:59, as the time pickers give it.
///
/// Material's `TimeOfDay` has no seconds and comes with Material; this
/// one stands on its own.
@immutable
class NeoTimeOfDay implements Comparable<NeoTimeOfDay> {
  /// Creates a time of day.
  const NeoTimeOfDay({required this.hour, this.minute = 0, this.second = 0})
    : assert(hour >= 0 && hour < 24, 'hour must be within 0 to 23.'),
      assert(minute >= 0 && minute < 60, 'minute must be within 0 to 59.'),
      assert(second >= 0 && second < 60, 'second must be within 0 to 59.');

  /// The time of [dateTime].
  NeoTimeOfDay.fromDateTime(DateTime dateTime)
    : hour = dateTime.hour,
      minute = dateTime.minute,
      second = dateTime.second;

  /// The time [duration] after midnight, wrapped to within a day.
  factory NeoTimeOfDay.fromDuration(Duration duration) {
    final seconds = duration.inSeconds % Duration.secondsPerDay;
    return NeoTimeOfDay(
      hour: seconds ~/ Duration.secondsPerHour,
      minute: seconds ~/ Duration.secondsPerMinute % 60,
      second: seconds % 60,
    );
  }

  /// The time now.
  factory NeoTimeOfDay.now() => NeoTimeOfDay.fromDateTime(DateTime.now());

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// The second, from 0 to 59.
  final int second;

  /// The time since midnight.
  Duration toDuration() =>
      Duration(hours: hour, minutes: minute, seconds: second);

  /// A copy with the given fields replaced.
  NeoTimeOfDay replacing({int? hour, int? minute, int? second}) => NeoTimeOfDay(
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    second: second ?? this.second,
  );

  /// The time on the 24-hour clock: `14:05`, or `14:05:30` with
  /// [seconds].
  String format({bool seconds = false}) {
    String two(int n) => n.toString().padLeft(2, '0');
    return [two(hour), two(minute), if (seconds) two(second)].join(':');
  }

  @override
  int compareTo(NeoTimeOfDay other) =>
      toDuration().compareTo(other.toDuration());

  @override
  bool operator ==(Object other) =>
      other is NeoTimeOfDay &&
      other.hour == hour &&
      other.minute == minute &&
      other.second == second;

  @override
  int get hashCode => Object.hash(hour, minute, second);

  @override
  String toString() => 'NeoTimeOfDay(${format(seconds: true)})';
}

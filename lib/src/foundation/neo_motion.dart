import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Durations and curves of the kit's animations.
///
/// Components use [Duration.zero] instead when the platform asks for
/// reduced motion (`MediaQuery.disableAnimationsOf`).
@immutable
class NeoMotion with Diagnosticable {
  /// Creates motion settings.
  const NeoMotion({
    this.press = const Duration(milliseconds: 90),
    this.pressHold = const Duration(milliseconds: 140),
    this.standard = const Duration(milliseconds: 200),
    this.slow = const Duration(milliseconds: 320),
    this.curve = Curves.easeOut,
    this.emphasizedCurve = Curves.easeOutCubic,
  });

  /// The default motion.
  static const defaults = NeoMotion();

  /// A control moving into its shadow and back.
  final Duration press;

  /// Minimum time a tapped control stays visibly pressed, so a quick tap is
  /// still seen.
  final Duration pressHold;

  /// Most state changes: toggles, fades, expanding.
  final Duration standard;

  /// Large movements: sheets, dialogs, page-sized changes.
  final Duration slow;

  /// Curve for [press] and [standard].
  final Curve curve;

  /// Curve for [slow], entering elements.
  final Curve emphasizedCurve;

  /// Returns a copy with the given values replaced.
  NeoMotion copyWith({
    Duration? press,
    Duration? pressHold,
    Duration? standard,
    Duration? slow,
    Curve? curve,
    Curve? emphasizedCurve,
  }) {
    return NeoMotion(
      press: press ?? this.press,
      pressHold: pressHold ?? this.pressHold,
      standard: standard ?? this.standard,
      slow: slow ?? this.slow,
      curve: curve ?? this.curve,
      emphasizedCurve: emphasizedCurve ?? this.emphasizedCurve,
    );
  }

  /// Linearly interpolates durations; curves switch at the midpoint.
  static NeoMotion lerp(NeoMotion a, NeoMotion b, double t) {
    if (identical(a, b)) return a;
    Duration d(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return NeoMotion(
      press: d(a.press, b.press),
      pressHold: d(a.pressHold, b.pressHold),
      standard: d(a.standard, b.standard),
      slow: d(a.slow, b.slow),
      curve: t < 0.5 ? a.curve : b.curve,
      emphasizedCurve: t < 0.5 ? a.emphasizedCurve : b.emphasizedCurve,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NeoMotion &&
        other.press == press &&
        other.pressHold == pressHold &&
        other.standard == standard &&
        other.slow == slow &&
        other.curve == curve &&
        other.emphasizedCurve == emphasizedCurve;
  }

  @override
  int get hashCode =>
      Object.hash(press, pressHold, standard, slow, curve, emphasizedCurve);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoMotion.defaults;
    properties
      ..add(
        DiagnosticsProperty<Duration>('press', press, defaultValue: d.press),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'pressHold',
          pressHold,
          defaultValue: d.pressHold,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'standard',
          standard,
          defaultValue: d.standard,
        ),
      )
      ..add(DiagnosticsProperty<Duration>('slow', slow, defaultValue: d.slow))
      ..add(DiagnosticsProperty<Curve>('curve', curve, defaultValue: d.curve))
      ..add(
        DiagnosticsProperty<Curve>(
          'emphasizedCurve',
          emphasizedCurve,
          defaultValue: d.emphasizedCurve,
        ),
      );
  }
}

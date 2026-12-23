import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Timing of the kit's state changes.
///
/// Pressing is instant: a control switches into its shadow at the touch and
/// back at the release, like a hard mechanical key. [standard] and [slow]
/// are for components that do animate (expanding, sheets, dialogs), which
/// should skip the animation when the platform asks for reduced motion
/// (`MediaQuery.disableAnimationsOf`).
@immutable
class NeoMotion with Diagnosticable {
  /// Creates motion settings.
  const NeoMotion({
    this.pressHold = const Duration(milliseconds: 80),
    this.standard = const Duration(milliseconds: 200),
    this.slow = const Duration(milliseconds: 320),
    this.curve = Curves.easeOut,
    this.emphasizedCurve = Curves.easeOutCubic,
  });

  /// The default motion.
  static const defaults = NeoMotion();

  /// How long a press is shown when it is released before any frame could
  /// show it: a quick tap in a scroll view delivers down and up together,
  /// and so do Enter and Space. Every other press follows the finger
  /// exactly.
  final Duration pressHold;

  /// Most animated state changes: toggles, fades, expanding.
  final Duration standard;

  /// Large movements: sheets, dialogs, page-sized changes.
  final Duration slow;

  /// Curve for [standard].
  final Curve curve;

  /// Curve for [slow], entering elements.
  final Curve emphasizedCurve;

  /// Returns a copy with the given values replaced.
  NeoMotion copyWith({
    Duration? pressHold,
    Duration? standard,
    Duration? slow,
    Curve? curve,
    Curve? emphasizedCurve,
  }) {
    return NeoMotion(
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
        other.pressHold == pressHold &&
        other.standard == standard &&
        other.slow == slow &&
        other.curve == curve &&
        other.emphasizedCurve == emphasizedCurve;
  }

  @override
  int get hashCode =>
      Object.hash(pressHold, standard, slow, curve, emphasizedCurve);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = NeoMotion.defaults;
    properties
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

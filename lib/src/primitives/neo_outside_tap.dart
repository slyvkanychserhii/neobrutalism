import 'dart:async';

import 'package:flutter/gestures.dart' show computeHitSlop;
import 'package:flutter/widgets.dart';

/// Tells a tap outside a `TapRegion` from a drag or a scroll that starts
/// there: give [down] to the region's `onTapOutside` and [up] to its
/// `onTapUpOutside`; [onTap] runs for a pointer that went down and up
/// outside without moving more than the slop of a tap.
///
/// [onTap] runs after the tap's own handlers, so a tap on another field
/// has moved the focus there first. Not exported: components use it to
/// leave the focus on a tap outside, but not on a scroll.
class NeoOutsideTap {
  /// Calls [onTap] for each tap outside.
  NeoOutsideTap(this.onTap);

  /// Called for a tap outside.
  final VoidCallback onTap;

  int? _pointer;
  Offset _from = Offset.zero;

  /// For the region's `onTapOutside`.
  void down(PointerDownEvent event) {
    _pointer = event.pointer;
    _from = event.position;
  }

  /// For the region's `onTapUpOutside`.
  void up(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    final moved = (event.position - _from).distance;
    if (moved > computeHitSlop(event.kind, null)) return;
    Timer.run(onTap);
  }
}

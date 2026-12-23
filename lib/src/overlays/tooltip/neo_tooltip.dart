import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/tooltip/neo_tooltip_style.dart';

/// A short [message] about [child], shown in a small box of the inverse
/// colors with a hard shadow, under the child (above it when there is no
/// room below).
///
/// It shows when a mouse rests on the child for [waitDuration], and hides
/// when the mouse leaves; on a touch screen it shows on a long press and
/// hides [showDuration] after the finger lifts. One tooltip shows at a
/// time. It follows the child as the page scrolls, and takes no taps.
/// Screen readers read the message as the child's tooltip, unless
/// [excludeFromSemantics].
///
/// The look comes from [style], then `NeoThemeData.tooltip`, then defaults
/// derived from the theme.
class NeoTooltip extends StatefulWidget {
  /// Creates a tooltip for [child].
  const NeoTooltip({
    required this.message,
    required this.child,
    super.key,
    this.preferBelow = true,
    this.waitDuration = const Duration(milliseconds: 500),
    this.showDuration = const Duration(milliseconds: 1500),
    this.excludeFromSemantics = false,
    this.style,
  });

  /// The text shown.
  final String message;

  /// The widget the tooltip is about.
  final Widget child;

  /// Whether it shows below the child when there is room on both sides.
  final bool preferBelow;

  /// How long a mouse rests on the child before it shows.
  final Duration waitDuration;

  /// How long it stays after a long press ends.
  final Duration showDuration;

  /// Whether screen readers leave the message out.
  final bool excludeFromSemantics;

  /// Overrides the theme's tooltip style.
  final NeoTooltipStyle? style;

  @override
  State<NeoTooltip> createState() => _NeoTooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(FlagProperty('preferBelow', value: preferBelow, ifFalse: 'above'));
  }
}

class _NeoTooltipState extends State<NeoTooltip> {
  // The one tooltip on screen.
  static _NeoTooltipState? _shown;

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    if (identical(_shown, this)) _shown = null;
    super.dispose();
  }

  // Leaving the tree, the overlay entry goes with it: only stop the
  // timer and give up the place of the one shown.
  @override
  void deactivate() {
    _timer?.cancel();
    if (identical(_shown, this)) _shown = null;
    super.deactivate();
  }

  void _later(Duration wait, VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(wait, () {
      if (mounted) action();
    });
  }

  void _show() {
    _timer?.cancel();
    if (_portal.isShowing) return;
    final other = _shown;
    if (other != null && !identical(other, this)) other._hide();
    _shown = this;
    setState(_portal.show);
  }

  void _hide() {
    _timer?.cancel();
    if (identical(_shown, this)) _shown = null;
    if (_portal.isShowing) {
      if (mounted) {
        setState(_portal.hide);
      } else {
        _portal.hide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget result = CompositedTransformTarget(link: _link, child: widget.child);
    result = RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(debugOwner: this),
              (recognizer) => recognizer
                ..onLongPress = _show
                ..onLongPressEnd = (_) => _later(widget.showDuration, _hide),
            ),
      },
      child: result,
    );
    result = MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) {
          _later(widget.waitDuration, _show);
        }
      },
      onExit: (_) => _hide(),
      child: result,
    );
    if (!widget.excludeFromSemantics) {
      result = Semantics(tooltip: widget.message, child: result);
    }
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _buildTooltip,
      child: result,
    );
  }

  Widget _buildTooltip(BuildContext context) {
    final target = this.context.findRenderObject();
    final overlay = Overlay.of(context).context.findRenderObject();
    if (target is! RenderBox ||
        overlay is! RenderBox ||
        !target.hasSize ||
        !overlay.hasSize) {
      return const SizedBox.shrink();
    }
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTooltipStyle>([
      widget.style,
      neo.tooltip,
      _defaults(neo),
    ]);
    final origin = target.localToGlobal(Offset.zero, ancestor: overlay);
    final media = MediaQuery.of(context);
    final box = NeoSurface(
      color: layers.value((s) => s.backgroundColor),
      borderColor: layers.value((s) => s.borderColor),
      borderWidth: layers.value((s) => s.borderWidth),
      shadowColor: layers.value((s) => s.shadowColor),
      shadowOffset: layers.value((s) => s.shadowOffset),
      radius: layers.value((s) => s.radius),
      padding: layers.value((s) => s.padding),
      child: Text(
        widget.message,
        style: layers
            .value((s) => s.textStyle)
            .copyWith(color: layers.value((s) => s.foregroundColor)),
      ),
    );
    // The follower's origin sits on the overlay's while the child is
    // where it was; it moves with the child as the page scrolls.
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: -origin,
          child: SizedBox.fromSize(
            size: overlay.size,
            child: CustomSingleChildLayout(
              delegate: _TooltipLayout(
                target: origin & target.size,
                gap: layers.value((s) => s.gap),
                margin: layers.value((s) => s.margin),
                maxWidth: layers.value((s) => s.maxWidth),
                insets: media.padding + media.viewInsets,
                preferBelow: widget.preferBelow,
              ),
              child: box,
            ),
          ),
        ),
      ),
    );
  }
}

/// Places the tooltip centred under [target], or above it when it does
/// not fit below and fits above, within the screen's margins.
class _TooltipLayout extends SingleChildLayoutDelegate {
  _TooltipLayout({
    required this.target,
    required this.gap,
    required this.margin,
    required this.maxWidth,
    required this.insets,
    required this.preferBelow,
  });

  final Rect target;
  final double gap;
  final double margin;
  final double maxWidth;
  final EdgeInsets insets;
  final bool preferBelow;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.max(
          0,
          math.min(
            maxWidth,
            constraints.maxWidth - insets.horizontal - 2 * margin,
          ),
        ),
        maxHeight: math.max(
          0,
          constraints.maxHeight - insets.vertical - 2 * margin,
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = insets.top + margin;
    final bottom = size.height - insets.bottom - margin;
    final below = target.bottom + gap;
    final above = target.top - gap - childSize.height;
    final fitsBelow = below + childSize.height <= bottom;
    final fitsAbove = above >= top;
    final y = preferBelow
        ? (fitsBelow || !fitsAbove ? below : above)
        : (fitsAbove || !fitsBelow ? above : below);
    final left = insets.left + margin;
    final right = size.width - insets.right - margin - childSize.width;
    final x = (target.center.dx - childSize.width / 2)
        .clamp(left, math.max(left, right))
        .toDouble();
    final clamped = y
        .clamp(top, math.max(top, bottom - childSize.height))
        .toDouble();
    return Offset(x, clamped);
  }

  @override
  bool shouldRelayout(_TooltipLayout oldDelegate) =>
      target != oldDelegate.target ||
      gap != oldDelegate.gap ||
      margin != oldDelegate.margin ||
      maxWidth != oldDelegate.maxWidth ||
      insets != oldDelegate.insets ||
      preferBelow != oldDelegate.preferBelow;
}

NeoTooltipStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  return NeoTooltipStyle(
    backgroundColor: c.inverse,
    foregroundColor: c.onInverse,
    borderColor: c.border,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    borderWidth: m.borderWidthThin,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.xs),
    gap: s.xs,
    margin: s.xs,
    maxWidth: 280,
    textStyle: neo.typography.label,
  );
}

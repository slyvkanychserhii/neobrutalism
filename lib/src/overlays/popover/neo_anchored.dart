import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// How a picker shows: in a bottom sheet, or in a dropdown under its
/// field, as the menu of a select.
enum NeoPickerPresentation {
  /// A bottom sheet over the page, with a title and a close button.
  sheet,

  /// A panel under the field (or above it, where there is no room below),
  /// as wide as the field or wider; a tap outside or Escape closes it.
  dropdown,
}

/// Shows [builder]'s widget in a route anchored to the box of [context]:
/// under it, or above it when it does not fit below, within the screen's
/// margins.
///
/// With [alignEnd] it lines up with the box's end side, else with its
/// start side. Its width is from the larger of [minWidth] and, with
/// [matchWidth], the box's width, up to [maxWidth]; its height up to
/// [maxHeight]. The page stays still under a clear barrier: a tap on it,
/// the back button or Escape closes the route with null. The focus is
/// held in it and goes back where it was when it closes.
Future<T?> showNeoAnchored<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool alignEnd = false,
  bool matchWidth = false,
  double minWidth = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
  double gap = 4,
  String barrierLabel = 'Dismiss',
}) {
  final navigator = Navigator.of(context);
  final box = context.findRenderObject();
  final overlay = navigator.overlay?.context.findRenderObject();
  if (box is! RenderBox || overlay is! RenderBox) return Future.value();
  final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final direction = Directionality.of(context);
  final margin = context.neo.spacing.xs;
  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierLabel: barrierLabel,
      barrierColor: const Color(0x00000000),
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => themes.wrap(
        Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) {
              final media = MediaQuery.of(context);
              return CustomSingleChildLayout(
                delegate: NeoAnchoredLayout(
                  anchor: anchor,
                  gap: gap,
                  margin: margin,
                  alignEnd: alignEnd,
                  minWidth: math.max(minWidth, matchWidth ? anchor.width : 0),
                  maxWidth: maxWidth,
                  maxHeight: maxHeight,
                  insets: media.padding + media.viewInsets,
                  textDirection: direction,
                ),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  child: builder(context),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// Places a child under [anchor], or above it when it does not fit
/// below, lined up with its start or end side, within the screen's
/// margins.
class NeoAnchoredLayout extends SingleChildLayoutDelegate {
  /// Creates the layout.
  NeoAnchoredLayout({
    required this.anchor,
    required this.gap,
    required this.margin,
    required this.alignEnd,
    required this.minWidth,
    required this.maxWidth,
    required this.maxHeight,
    required this.insets,
    required this.textDirection,
  });

  /// The box the child hangs from, in the layout's space.
  final Rect anchor;

  /// Space between the box and the child.
  final double gap;

  /// Least space between the child and the screen's edges.
  final double margin;

  /// Whether the child lines up with the box's end side.
  final bool alignEnd;

  /// Least width of the child, as far as the screen allows.
  final double minWidth;

  /// Most width of the child.
  final double maxWidth;

  /// Most height of the child.
  final double maxHeight;

  /// The screen's insets: system bars and the keyboard.
  final EdgeInsets insets;

  /// The reading direction, for the start and end sides.
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = math.max<double>(
      0,
      constraints.maxWidth - insets.horizontal - 2 * margin,
    );
    final height = math.max<double>(
      0,
      constraints.maxHeight - insets.vertical - 2 * margin,
    );
    final least = math.min(minWidth, width);
    return BoxConstraints(
      minWidth: least,
      maxWidth: math.max(least, math.min(maxWidth, width)),
      maxHeight: math.min(maxHeight, height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = insets.left + margin;
    final right = math.max(
      left,
      size.width - insets.right - margin - childSize.width,
    );
    final rtl = textDirection == TextDirection.rtl;
    final x = alignEnd != rtl ? anchor.right - childSize.width : anchor.left;
    final top = insets.top + margin;
    final bottom = size.height - insets.bottom - margin;
    final below = anchor.bottom + gap;
    final above = anchor.top - gap - childSize.height;
    double y;
    if (below + childSize.height <= bottom) {
      y = below;
    } else if (above >= top) {
      y = above;
    } else {
      // Fits neither way: on the side with more room, held on screen.
      y = bottom - anchor.bottom > anchor.top - top ? below : above;
    }
    return Offset(
      x.clamp(left, right),
      y.clamp(top, math.max(top, bottom - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(NeoAnchoredLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      gap != oldDelegate.gap ||
      margin != oldDelegate.margin ||
      alignEnd != oldDelegate.alignEnd ||
      minWidth != oldDelegate.minWidth ||
      maxWidth != oldDelegate.maxWidth ||
      maxHeight != oldDelegate.maxHeight ||
      insets != oldDelegate.insets ||
      textDirection != oldDelegate.textDirection;
}

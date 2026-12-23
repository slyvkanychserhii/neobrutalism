import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';

/// The shadow of a toggle for each state: small, lifted by 2 px on hover,
/// none when disabled. Shared by checkbox, radio and switch defaults.
WidgetStateProperty<Offset> neoToggleShadow(NeoThemeData neo) {
  final offset = neo.metrics.shadowOffsetSmall;
  final lifted = offset + Offset(offset.dx.sign * 2, offset.dy.sign * 2);
  return WidgetStateProperty.fromMap({
    WidgetState.disabled: Offset.zero,
    // A press moves by the resting shadow, hovered or not.
    WidgetState.pressed: offset,
    WidgetState.hovered: lifted,
    WidgetState.any: offset,
  });
}

/// The label color of a toggle for each state.
WidgetStateProperty<Color> neoToggleLabelColor(NeoThemeData neo) =>
    WidgetStateProperty.fromMap({
      WidgetState.disabled: neo.colors.onDisabled,
      WidgetState.any: neo.colors.onBackground,
    });

/// The behaviour and layout shared by `NeoCheckbox`, `NeoRadio` and
/// `NeoSwitch`: a `NeoInteraction` with the right screen reader role, the
/// control, and an optional label.
///
/// Without a label the control sits centred in a square of at least
/// `NeoMetrics.minTapTarget`. With one, the whole row is the control,
/// at least that high, and the label wraps.
class NeoToggleFrame extends StatelessWidget {
  /// Creates the frame.
  const NeoToggleFrame({
    required this.on,
    required this.onPressed,
    required this.control,
    required this.labelColor,
    required this.textStyle,
    required this.gap,
    super.key,
    this.label,
    this.semanticLabel,
    this.checked,
    this.mixed,
    this.toggled,
    this.inMutuallyExclusiveGroup,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  });

  /// Whether the control is on; adds [WidgetState.selected] to the states
  /// the look is resolved for.
  final bool on;

  /// Called on activation; disabled when null.
  final VoidCallback? onPressed;

  /// Builds the control for the current states.
  final Widget Function(Set<WidgetState> states) control;

  /// Color of the label for the current states.
  final Color Function(Set<WidgetState> states) labelColor;

  /// Style of the label.
  final TextStyle textStyle;

  /// Space between the control and the label.
  final double gap;

  /// Text after the control; pressing it toggles too.
  final String? label;

  /// See `NeoInteraction.semanticLabel`.
  final String? semanticLabel;

  /// See `NeoInteraction.checked`.
  final bool? checked;

  /// See `NeoInteraction.mixed`.
  final bool? mixed;

  /// See `NeoInteraction.toggled`.
  final bool? toggled;

  /// See `NeoInteraction.inMutuallyExclusiveGroup`.
  final bool? inMutuallyExclusiveGroup;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  @override
  Widget build(BuildContext context) {
    final minTap = context.neo.metrics.minTapTarget;
    return NeoInteraction(
      onPressed: onPressed,
      isButton: false,
      checked: checked,
      mixed: mixed,
      toggled: toggled,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      enableFeedback: enableFeedback,
      builder: (context, states) {
        final resolved = {...states, if (on) WidgetState.selected};
        final label = this.label;
        if (label == null) {
          return ConstrainedBox(
            constraints: BoxConstraints(minWidth: minTap, minHeight: minTap),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: control(resolved),
            ),
          );
        }
        return NeoLeadingLayout(
          minHeight: minTap,
          gap: gap,
          leading: control(resolved),
          label: Text(
            label,
            style: textStyle.copyWith(color: labelColor(resolved)),
          ),
        );
      },
    );
  }
}

/// The children of a [NeoLeadingLayout].
enum NeoLeadingSlot {
  /// The widget at the start.
  leading,

  /// The widget after it.
  label,
}

/// A leading widget and a label after it that takes the rest of the width
/// and wraps. Works in unbounded width too, unlike a `Row` with
/// `Flexible`. A short label is centred on the leading widget; a label
/// more than twice as high starts at its top.
class NeoLeadingLayout
    extends SlottedMultiChildRenderObjectWidget<NeoLeadingSlot, RenderBox> {
  /// Creates the layout.
  const NeoLeadingLayout({
    required this.leading,
    required this.label,
    required this.gap,
    super.key,
    this.minHeight = 0,
  });

  /// The widget at the start.
  final Widget leading;

  /// The widget after it.
  final Widget label;

  /// Space between them.
  final double gap;

  /// Minimum height of the whole; the content is centred in it.
  final double minHeight;

  @override
  Iterable<NeoLeadingSlot> get slots => NeoLeadingSlot.values;

  @override
  Widget? childForSlot(NeoLeadingSlot slot) => switch (slot) {
    NeoLeadingSlot.leading => leading,
    NeoLeadingSlot.label => label,
  };

  @override
  RenderNeoLeadingLayout createRenderObject(BuildContext context) =>
      RenderNeoLeadingLayout(
        gap: gap,
        minHeight: minHeight,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderNeoLeadingLayout renderObject,
  ) {
    renderObject
      ..gap = gap
      ..minHeight = minHeight
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of [NeoLeadingLayout].
class RenderNeoLeadingLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<NeoLeadingSlot, RenderBox> {
  /// Creates the render object.
  RenderNeoLeadingLayout({
    required double gap,
    required double minHeight,
    required TextDirection textDirection,
  }) : _gap = gap,
       _minHeight = minHeight,
       _textDirection = textDirection;

  /// See [NeoLeadingLayout.gap].
  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  /// See [NeoLeadingLayout.minHeight].
  double get minHeight => _minHeight;
  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  /// Which side the leading widget is on.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _leading => childForSlot(NeoLeadingSlot.leading)!;
  RenderBox get _label => childForSlot(NeoLeadingSlot.label)!;

  double _leadingWidth(double height) =>
      _leading.getMaxIntrinsicWidth(height) + _gap;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _leadingWidth(height) + _label.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _leadingWidth(height) + _label.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width);

  double _intrinsicHeight(double width) {
    final leading = _leading.getMaxIntrinsicHeight(double.infinity);
    final rest = math.max(
      0,
      width - _leading.getMaxIntrinsicWidth(double.infinity) - _gap,
    );
    return math.max(
      _minHeight,
      math.max(leading, _label.getMaxIntrinsicHeight(rest.toDouble())),
    );
  }

  ({Size size, Size leading, Size label}) _measure(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints c) layoutChild,
  ) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final leading = layoutChild(_leading, loose);
    final labelMax = math.max(0, constraints.maxWidth - leading.width - _gap);
    final label = layoutChild(
      _label,
      loose.copyWith(maxWidth: labelMax.toDouble()),
    );
    final size = constraints.constrain(
      Size(
        leading.width + _gap + label.width,
        math.max(_minHeight, math.max(leading.height, label.height)),
      ),
    );
    return (size: size, leading: leading, label: label);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, (child, c) => child.getDryLayout(c)).size;

  @override
  void performLayout() {
    final m = _measure(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    size = m.size;
    final ltr = _textDirection == TextDirection.ltr;
    final content = math.max(m.leading.height, m.label.height);
    final top = (size.height - content) / 2;
    final tall = m.label.height > 2 * m.leading.height;
    double centred(double h) => top + (content - h) / 2;
    (_leading.parentData! as BoxParentData).offset = Offset(
      ltr ? 0 : size.width - m.leading.width,
      tall ? top : centred(m.leading.height),
    );
    (_label.parentData! as BoxParentData).offset = Offset(
      ltr
          ? m.leading.width + _gap
          : size.width - m.leading.width - _gap - m.label.width,
      tall ? top : centred(m.label.height),
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _label.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (_label.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

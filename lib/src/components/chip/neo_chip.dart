import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/foundation/neo_metrics.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/chip/neo_chip_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// A compact control for a choice, a filter or an entered item.
///
/// * With [onSelected] it toggles: a tap calls `onSelected(!selected)`. A
///   selected chip is inverted and shows a check mark, so the choice never
///   relies on color alone.
/// * With [onDeleted] it has a delete zone at its end: a cross the full
///   height of the chip, set off by a line. The zone is a separate button,
///   labelled [deleteLabel] for screen readers, and also takes touches on
///   the border and shadow beside it. Pressing it never presses the chip.
/// * With neither it is shown disabled.
///
/// Its look comes from [style], then `NeoThemeData.chip`, then defaults
/// derived from the theme. With its shadow it is at least
/// `NeoMetrics.minTapTarget` high.
class NeoChip extends StatefulWidget {
  /// Creates a chip.
  const NeoChip({
    required this.label,
    super.key,
    this.selected = false,
    this.onSelected,
    this.icon,
    this.onDeleted,
    this.deleteLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.enableFeedback = true,
  }) : assert(
         onDeleted == null || deleteLabel != null,
         'A deletable chip needs a deleteLabel for screen readers.',
       );

  /// The text; screen readers get it as is.
  final String label;

  /// Whether the chip is selected.
  final bool selected;

  /// Called with the new value when the chip is toggled. The chip does not
  /// change [selected] itself.
  final ValueChanged<bool>? onSelected;

  /// Widget before the label; replaced by a check mark while [selected].
  final Widget? icon;

  /// Called when the delete zone is pressed. Shows the zone when not null.
  final VoidCallback? onDeleted;

  /// Label of the delete zone for screen readers, e.g. "Remove Kyiv".
  /// Required with [onDeleted].
  final String? deleteLabel;

  /// Overrides the theme's chip style.
  final NeoChipStyle? style;

  /// See `NeoInteraction.focusNode`.
  final FocusNode? focusNode;

  /// See `NeoInteraction.autofocus`.
  final bool autofocus;

  /// See `NeoInteraction.statesController`.
  final WidgetStatesController? statesController;

  /// See `NeoInteraction.enableFeedback`.
  final bool enableFeedback;

  /// Whether the chip reacts to input.
  bool get enabled => onSelected != null || onDeleted != null;

  @override
  State<NeoChip> createState() => _NeoChipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        FlagProperty(
          'deletable',
          value: onDeleted != null,
          ifTrue: 'deletable',
        ),
      )
      ..add(
        DiagnosticsProperty<NeoChipStyle>('style', style, defaultValue: null),
      );
  }
}

class _NeoChipState extends State<NeoChip> {
  // States of the delete zone, shown by the slot inside the chip.
  final _deleteStates = WidgetStatesController();

  @override
  void dispose() {
    _deleteStates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final widget = this.widget;
    final layers = NeoStyleLayers<NeoChipStyle>([
      widget.style,
      neo.chip,
      _defaults(neo),
    ]);
    final textDirection = Directionality.of(context);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final space = NeoMetrics.insetsFor(restingShadow);
    final minTap = neo.metrics.minTapTarget;
    final height = layers.value((s) => s.height);
    final constraints = BoxConstraints(
      minWidth: minTap,
      minHeight: math.max(height + space.vertical, minTap),
    );
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final iconSize = layers.value((s) => s.iconSize);
    final gap = layers.value((s) => s.gap);
    final textStyle = layers.value((s) => s.textStyle);
    final uppercase = layers.value((s) => s.uppercase);
    final deletable = widget.onDeleted != null;
    var padding = layers.value((s) => s.padding).resolve(textDirection);
    // The delete zone is a square the height of the inside of the box.
    final slotWidth = math.max(height - 2 * borderWidth, iconSize);
    if (deletable) {
      // The zone brings its own space at the end.
      padding = textDirection == TextDirection.ltr
          ? padding.copyWith(right: 0)
          : padding.copyWith(left: 0);
    }

    Widget chip(Set<WidgetState> states) {
      final foreground = layers.resolve((s) => s.foregroundColor, states);
      final background = layers.resolve((s) => s.backgroundColor, states);
      Widget content = NeoButtonLabel(
        label: widget.label,
        uppercase: uppercase,
        gap: gap,
        icon: widget.selected ? const Icon(NeoIcons.check) : widget.icon,
      );
      if (deletable) {
        content = _ChipBody(
          trailingWidth: slotWidth,
          textDirection: textDirection,
          label: Padding(
            padding: EdgeInsetsDirectional.only(end: 2 * gap),
            child: content,
          ),
          trailing: _DeleteSlot(
            states: _deleteStates,
            foreground: foreground,
            lineWidth: borderWidth,
            focusColor: neo.colors.focus,
            focusWidth: neo.metrics.borderWidthThin,
          ),
        );
      } else {
        content = Align(widthFactor: 1, heightFactor: 1, child: content);
      }
      return ConstrainedBox(
        constraints: constraints,
        child: NeoSurface(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          color: background,
          foregroundColor: foreground,
          borderColor: layers.resolve((s) => s.borderColor, states),
          shadowColor: layers.resolve((s) => s.shadowColor, states),
          shadowOffset: layers.resolve((s) => s.shadowOffset, states),
          shadowSpace: restingShadow,
          borderWidth: borderWidth,
          radius: radius,
          padding: padding,
          child: IconTheme.merge(
            data: IconThemeData(size: iconSize, color: foreground),
            child: DefaultTextStyle.merge(
              style: textStyle.copyWith(color: foreground),
              textAlign: TextAlign.center,
              child: content,
            ),
          ),
        ),
      );
    }

    // Hovering or pressing the delete zone shows on the whole chip: it
    // lifts and presses like any chip, without toggling it.
    Widget withDelete(Set<WidgetState> states) {
      if (!deletable) return chip(states);
      return ValueListenableBuilder<Set<WidgetState>>(
        valueListenable: _deleteStates,
        builder: (context, delete, _) => chip({
          ...states,
          for (final state in const [WidgetState.hovered, WidgetState.pressed])
            if (delete.contains(state)) state,
        }),
      );
    }

    Widget main;
    if (widget.onSelected == null) {
      final states = {
        if (widget.selected) WidgetState.selected,
        if (!widget.enabled) WidgetState.disabled,
      };
      main = Semantics(
        container: true,
        enabled: widget.enabled,
        // Only a chip that can be selected reports a selected state.
        selected: widget.selected ? true : null,
        child: withDelete(states),
      );
    } else {
      main = NeoInteraction(
        onPressed: () => widget.onSelected!(!widget.selected),
        selected: widget.selected,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        statesController: widget.statesController,
        enableFeedback: widget.enableFeedback,
        builder: (context, states) => withDelete(states),
      );
    }
    if (!deletable) return main;

    // The delete zone lies over the end of the chip, not inside it, so a
    // touch there never reaches the chip. It covers the slot plus the
    // border and the shadow on that side.
    final endShadow = textDirection == TextDirection.ltr
        ? space.right
        : space.left;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        main,
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: 0,
          width: slotWidth + borderWidth + endShadow,
          child: NeoInteraction(
            onPressed: widget.onDeleted,
            statesController: _deleteStates,
            semanticLabel: widget.deleteLabel,
            excludeSemantics: true,
            enableFeedback: widget.enableFeedback,
            builder: (context, states) => const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

/// The visible part of the delete zone: a cross after a line, outlined
/// when focused. Hover and press show on the whole chip, as on any chip.
class _DeleteSlot extends StatelessWidget {
  const _DeleteSlot({
    required this.states,
    required this.foreground,
    required this.lineWidth,
    required this.focusColor,
    required this.focusWidth,
  });

  final ValueListenable<Set<WidgetState>> states;
  final Color foreground;
  final double lineWidth;
  final Color focusColor;
  final double focusWidth;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: foreground, width: lineWidth),
        ),
      ),
      child: ValueListenableBuilder<Set<WidgetState>>(
        valueListenable: states,
        builder: (context, states, child) => DecoratedBox(
          decoration: BoxDecoration(
            border: states.contains(WidgetState.focused)
                ? Border.all(color: focusColor, width: focusWidth)
                : null,
          ),
          child: child,
        ),
        child: Center(child: Icon(NeoIcons.close, color: foreground)),
      ),
    );
  }
}

enum _BodySlot { label, trailing }

/// The label and, at its end, a fixed-width slot the full height of the
/// chip. Unlike a `Row` with `Flexible`, it works in unbounded width too.
class _ChipBody
    extends SlottedMultiChildRenderObjectWidget<_BodySlot, RenderBox> {
  const _ChipBody({
    required this.label,
    required this.trailing,
    required this.trailingWidth,
    required this.textDirection,
  });

  final Widget label;
  final Widget trailing;
  final double trailingWidth;
  final TextDirection textDirection;

  @override
  Iterable<_BodySlot> get slots => _BodySlot.values;

  @override
  Widget? childForSlot(_BodySlot slot) => switch (slot) {
    _BodySlot.label => label,
    _BodySlot.trailing => trailing,
  };

  @override
  _RenderChipBody createRenderObject(BuildContext context) =>
      _RenderChipBody(trailingWidth, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderChipBody renderObject) {
    renderObject
      ..trailingWidth = trailingWidth
      ..textDirection = textDirection;
  }
}

class _RenderChipBody extends RenderBox
    with SlottedContainerRenderObjectMixin<_BodySlot, RenderBox> {
  _RenderChipBody(this._trailingWidth, this._textDirection);

  double get trailingWidth => _trailingWidth;
  double _trailingWidth;
  set trailingWidth(double value) {
    if (value == _trailingWidth) return;
    _trailingWidth = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _label => childForSlot(_BodySlot.label)!;
  RenderBox get _trailing => childForSlot(_BodySlot.trailing)!;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _label.getMinIntrinsicWidth(height) + _trailingWidth;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _label.getMaxIntrinsicWidth(height) + _trailingWidth;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _label.getMinIntrinsicHeight(math.max(0, width - _trailingWidth));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _label.getMaxIntrinsicHeight(math.max(0, width - _trailingWidth));

  BoxConstraints _labelConstraints(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.max(0, constraints.maxWidth - _trailingWidth),
        maxHeight: constraints.maxHeight,
      );

  Size _sizeFor(BoxConstraints constraints, Size label) =>
      constraints.constrain(Size(label.width + _trailingWidth, label.height));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _sizeFor(
    constraints,
    _label.getDryLayout(_labelConstraints(constraints)),
  );

  @override
  void performLayout() {
    final label = _label
      ..layout(_labelConstraints(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, label.size);
    _trailing.layout(BoxConstraints.tight(Size(_trailingWidth, size.height)));
    final ltr = _textDirection == TextDirection.ltr;
    (label.parentData! as BoxParentData).offset = Offset(
      ltr ? 0 : size.width - label.size.width,
      (size.height - label.size.height) / 2,
    );
    (_trailing.parentData! as BoxParentData).offset = Offset(
      ltr ? size.width - _trailingWidth : 0,
      0,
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

NeoChipStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final offset = m.shadowOffsetSmall;
  // Hover lifts the chip 2 px further from its shadow.
  final lifted = offset + Offset(offset.dx.sign * 2, offset.dy.sign * 2);
  return NeoChipStyle(
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.disabled,
      WidgetState.selected: c.inverse,
      WidgetState.any: c.surface,
    }),
    foregroundColor: WidgetStateProperty.fromMap({
      WidgetState.disabled: c.onDisabled,
      WidgetState.selected: c.onInverse,
      WidgetState.any: c.onSurface,
    }),
    borderColor: EnabledOr(c.border, c.onDisabled),
    shadowColor: WidgetStatePropertyAll(c.shadow),
    shadowOffset: WidgetStateProperty.fromMap({
      WidgetState.disabled: Offset.zero,
      WidgetState.pressed: offset,
      WidgetState.hovered: lifted,
      WidgetState.any: offset,
    }),
    borderWidth: m.borderWidthThin,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.sm),
    // With the small shadow below it, exactly the tap target.
    height: math.max(0, m.minTapTarget - offset.dy.abs()),
    iconSize: 18,
    gap: s.xxs,
    textStyle: neo.typography.label,
    uppercase: true,
  );
}

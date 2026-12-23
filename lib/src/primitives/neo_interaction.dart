import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// Builds the look of an interactive element from its current states.
typedef NeoInteractionBuilder =
    Widget Function(BuildContext context, Set<WidgetState> states);

/// The behaviour shared by every interactive component: pointer, keyboard,
/// focus, hover, press, haptics and semantics.
///
/// It has no look of its own; [builder] draws one from the current
/// [WidgetState]s:
///
/// * [WidgetState.disabled] when both [onPressed] and [onLongPress] are
///   null;
/// * [WidgetState.pressed] exactly while held, like a hard key. A press no
///   frame has shown yet when it ends — a quick tap in a scroll view
///   delivers down and up together, and so do Enter and Space — stays for
///   `NeoMotion.pressHold` so it is seen;
/// * [WidgetState.hovered] while a mouse is over it;
/// * [WidgetState.focused] while it has keyboard focus and focus should be
///   shown (not after a tap);
/// * [WidgetState.selected] when [selected] is true.
///
/// [builder] runs only when these states change.
///
/// Enter and Space activate it when the app provides the default shortcuts
/// (`WidgetsApp` and its descendants do).
class NeoInteraction extends StatefulWidget {
  /// Creates an interactive region.
  const NeoInteraction({
    required this.builder,
    required this.onPressed,
    super.key,
    this.onLongPress,
    this.selected,
    this.checked,
    this.mixed,
    this.toggled,
    this.inMutuallyExclusiveGroup,
    this.expanded,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.mouseCursor,
    this.enableFeedback = true,
    this.isButton = true,
    this.semanticsRole,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    this.excludeSemantics = false,
  });

  /// Draws the element for the current states.
  final NeoInteractionBuilder builder;

  /// Called on tap, Enter, Space or a screen reader's activate action.
  final VoidCallback? onPressed;

  /// Called on long press and a screen reader's long-press action.
  final VoidCallback? onLongPress;

  /// Whether the element is selected; adds [WidgetState.selected] and the
  /// selected semantics flag. Null for elements that cannot be selected.
  final bool? selected;

  /// Checked state for screen readers, for checkboxes and radios. Null for
  /// elements that are not checkable.
  final bool? checked;

  /// Whether a tristate checkbox is partly checked, for screen readers.
  final bool? mixed;

  /// On/off state for screen readers, for switches. Null for elements that
  /// are not switches.
  final bool? toggled;

  /// Whether screen readers should treat it as one choice of a group, as
  /// for radios.
  final bool? inMutuallyExclusiveGroup;

  /// Whether what it opens (a menu, a list) is open, for screen readers.
  /// Null for elements that open nothing.
  final bool? expanded;

  /// Focus node; one is created when null.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Controller holding the states, to read or drive them from outside.
  /// One is created when null.
  final WidgetStatesController? statesController;

  /// Cursor over the element. Defaults to a click cursor when enabled and
  /// the basic cursor when disabled.
  final MouseCursor? mouseCursor;

  /// Whether activation plays a selection click haptic.
  final bool enableFeedback;

  /// Whether screen readers announce it as a button.
  final bool isButton;

  /// The role screen readers give it, such as [SemanticsRole.tab]; none by
  /// default.
  final SemanticsRole? semanticsRole;

  /// Label for screen readers. Child text is still read unless
  /// [excludeSemantics] is true.
  final String? semanticLabel;

  /// Value for screen readers, such as the chosen item of a select.
  final String? semanticValue;

  /// Hint for screen readers, such as helper or error text.
  final String? semanticHint;

  /// Whether to hide the child's semantics, e.g. when [semanticLabel]
  /// already describes an icon-only button.
  final bool excludeSemantics;

  /// Whether the element reacts to input.
  bool get enabled => onPressed != null || onLongPress != null;

  @override
  State<NeoInteraction> createState() => _NeoInteractionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('mixed', mixed, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('semanticHint', semanticHint, defaultValue: null));
  }
}

class _NeoInteractionState extends State<NeoInteraction> {
  WidgetStatesController? _ownController;
  WidgetStatesController get _states =>
      widget.statesController ?? (_ownController ??= WidgetStatesController());

  Duration _pressHold = Duration.zero;
  Timer? _holdTimer;

  // Whether a frame has been drawn since the current press began; the id
  // ignores callbacks left over from earlier presses.
  bool _frameSinceDown = false;
  int _pressId = 0;

  bool get _pressed => _states.value.contains(WidgetState.pressed);

  @override
  void initState() {
    super.initState();
    _syncStates();
    _states.addListener(_onStatesChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pressHold = context.neo.motion.pressHold;
  }

  @override
  void didUpdateWidget(NeoInteraction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.statesController != oldWidget.statesController) {
      (oldWidget.statesController ?? _ownController)?.removeListener(
        _onStatesChanged,
      );
      if (widget.statesController != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _states.addListener(_onStatesChanged);
    }
    _syncStates();
    if (!widget.enabled) _reset();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _states.removeListener(_onStatesChanged);
    _ownController?.dispose();
    super.dispose();
  }

  void _syncStates() {
    _states
      ..update(WidgetState.disabled, !widget.enabled)
      ..update(WidgetState.selected, widget.selected ?? false);
  }

  void _onStatesChanged() {
    if (mounted) setState(() {});
  }

  void _down() {
    if (!widget.enabled) return;
    _holdTimer?.cancel();
    _frameSinceDown = false;
    final id = ++_pressId;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (id == _pressId) _frameSinceDown = true;
    });
    _states.update(WidgetState.pressed, true);
  }

  // Release when the finger lifts, unless no frame has shown the press yet.
  void _up() {
    if (!_pressed) return;
    _holdTimer?.cancel();
    if (_frameSinceDown) {
      _release();
    } else {
      _holdTimer = Timer(_pressHold, _release);
    }
  }

  // The pointer left or the gesture lost to another (e.g. a scroll): it
  // was not a tap, so nothing needs to stay visible.
  void _cancel() {
    if (_pressed) _release();
  }

  void _release() {
    if (!mounted) return;
    _holdTimer?.cancel();
    _states.update(WidgetState.pressed, false);
  }

  void _reset() {
    _holdTimer?.cancel();
    _pressId++;
    _states
      ..update(WidgetState.pressed, false)
      ..update(WidgetState.hovered, false)
      ..update(WidgetState.focused, false);
  }

  void _feedback() {
    if (widget.enableFeedback) unawaited(HapticFeedback.selectionClick());
  }

  void _handleTap() {
    _feedback();
    widget.onPressed?.call();
  }

  void _handleLongPress() {
    _feedback();
    widget.onLongPress?.call();
  }

  void _handleKeyboardActivate() {
    if (widget.onPressed == null) return;
    _down();
    _up();
    _handleTap();
  }

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        _handleKeyboardActivate();
        return null;
      },
    ),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) {
        _handleKeyboardActivate();
        return null;
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final hasTap = widget.onPressed != null;
    final hasLongPress = widget.onLongPress != null;

    return Semantics(
      container: true,
      button: widget.isButton,
      role: widget.semanticsRole,
      enabled: enabled,
      selected: widget.selected,
      checked: widget.checked,
      mixed: widget.mixed,
      toggled: widget.toggled,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
      expanded: widget.expanded,
      label: widget.semanticLabel,
      value: widget.semanticValue,
      hint: widget.semanticHint,
      onTap: hasTap ? _handleTap : null,
      onLongPress: hasLongPress ? _handleLongPress : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        actions: _actions,
        mouseCursor:
            widget.mouseCursor ??
            (enabled ? SystemMouseCursors.click : MouseCursor.defer),
        onShowFocusHighlight: (value) =>
            _states.update(WidgetState.focused, value),
        onShowHoverHighlight: (value) =>
            _states.update(WidgetState.hovered, value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => _down() : null,
          onTapUp: enabled ? (_) => _up() : null,
          onTapCancel: enabled ? _cancel : null,
          onTap: hasTap ? _handleTap : null,
          onLongPress: hasLongPress ? _handleLongPress : null,
          // Exclude only the content: excluding at the Semantics above
          // would also drop the focus semantics of FocusableActionDetector.
          child: ExcludeSemantics(
            excluding: widget.excludeSemantics,
            child: widget.builder(context, _states.value),
          ),
        ),
      ),
    );
  }
}

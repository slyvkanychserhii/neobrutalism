import 'dart:async';
import 'dart:ui' show BoxWidthStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show computeHitSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/text_field/neo_text_magnifier.dart';
import 'package:neobrutalism/src/components/text_field/neo_text_selection.dart';
import 'package:neobrutalism/src/components/text_field/text_field_defaults.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_outside_tap.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

/// A text field: a bordered box with a hard shadow, an optional label
/// above it and helper or error text below it.
///
/// Editing, the cursor, selection, keyboard shortcuts, undo and autofill
/// come from Flutter's [EditableText]; selection handles and the context
/// menu are the kit's own ([NeoTextSelectionControls],
/// [NeoTextSelectionToolbar]), or the system menu on iOS 16 and later.
///
/// * [error] puts the field in [WidgetState.error]: by default the border
///   and shadow turn `danger`, and the error replaces [helper].
/// * [clearLabel] adds a clear button while there is text; the label is
///   what screen readers announce for it.
/// * [revealLabel] adds an eye button to an [obscureText] field that shows
///   or hides the text.
/// * [maxLength] limits the text and shows a counter.
///
/// Its look comes from [style], then `NeoThemeData.textField`, then
/// defaults derived from the theme. A focused field shows the focus ring
/// of the kit, as every control does. A tap outside the field takes the
/// focus away, on every platform; a scroll or a drag does not.
class NeoTextField extends StatefulWidget {
  /// Creates a text field.
  const NeoTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.suffix,
    this.clearLabel,
    this.revealLabel,
    this.semanticLabel,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.scrollPadding = const EdgeInsets.all(20),
    this.style,
  }) : assert(
         !obscureText || maxLines == 1,
         'An obscured field has a single line.',
       ),
       assert(maxLines == null || maxLines > 0, 'maxLines must be positive.'),
       assert(
         minLines == null ||
             minLines > 0 && (maxLines == null || minLines <= maxLines),
         'minLines must be positive and at most maxLines.',
       ),
       assert(
         maxLength == null || maxLength > 0,
         'maxLength must be positive.',
       );

  /// Holds the text; one is created when null.
  final TextEditingController? controller;

  /// Focus node; one is created when null.
  final FocusNode? focusNode;

  /// Text above the box; also the field's label for screen readers.
  final String? label;

  /// Text in the box while it is empty.
  final String? hint;

  /// Text below the box.
  final String? helper;

  /// Error text below the box, in place of [helper]; puts the field in
  /// [WidgetState.error].
  final String? error;

  /// Widget before the text, usually an icon, or a text that never changes
  /// such as a country code; sized and colored by an [IconTheme] and a
  /// [DefaultTextStyle] of the field.
  final Widget? prefix;

  /// Widget after the text, usually an icon or an icon button, or a text
  /// such as a unit; styled as [prefix].
  final Widget? suffix;

  /// When not null, a clear button shows while there is text, and screen
  /// readers announce it with this label.
  final String? clearLabel;

  /// When not null and [obscureText] is true, an eye button shows or hides
  /// the text; screen readers announce it with this label, as a switch
  /// that is on while the text shows.
  final String? revealLabel;

  /// Label for screen readers when there is no [label].
  final String? semanticLabel;

  /// Whether the field takes input; a disabled field cannot be focused.
  final bool enabled;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// See [EditableText.autofocus].
  final bool autofocus;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// See [EditableText.obscuringCharacter].
  final String obscuringCharacter;

  /// The keyboard to show; text for one line and multiline otherwise when
  /// null.
  final TextInputType? keyboardType;

  /// See [EditableText.textInputAction].
  final TextInputAction? textInputAction;

  /// See [EditableText.textCapitalization].
  final TextCapitalization textCapitalization;

  /// See [EditableText.autocorrect].
  final bool autocorrect;

  /// See [EditableText.enableSuggestions].
  final bool enableSuggestions;

  /// See [EditableText.autofillHints].
  final Iterable<String>? autofillHints;

  /// See [EditableText.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// Most lines to show; null for no limit.
  final int? maxLines;

  /// Fewest lines to show.
  final int? minLines;

  /// Most characters allowed; shows a counter.
  final int? maxLength;

  /// See [EditableText.textAlign].
  final TextAlign textAlign;

  /// Called when the user changes the text, clear button included.
  final ValueChanged<String>? onChanged;

  /// See [EditableText.onSubmitted].
  final ValueChanged<String>? onSubmitted;

  /// See [EditableText.onEditingComplete].
  final VoidCallback? onEditingComplete;

  /// Called on each tap on the field.
  final VoidCallback? onTap;

  /// See [EditableText.scrollPadding].
  final EdgeInsets scrollPadding;

  /// Overrides the theme's text field style.
  final NeoTextFieldStyle? style;

  /// How long the handle under a lone cursor stays without a change: it
  /// goes with the fourth blink of the cursor, which shows for half a
  /// second and hides for half a second, from a tap on.
  static const Duration cursorHandleTimeout = Duration(milliseconds: 3500);

  @override
  State<NeoTextField> createState() => _NeoTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('error', error, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null));
  }
}

class _NeoTextFieldState extends State<NeoTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final _gestures = _NeoGestureBuilder(this);
  bool _hovered = false;
  bool _showSelectionHandles = false;
  bool _revealed = false;
  Timer? _cursorHandleTimer;
  // The box presses into its shadow while a pointer is down on it, as a
  // button does, unless it already has the focus. A move past a tap's
  // slop (a scroll, a selection drag) lets go, and a press on one of its
  // buttons presses only the button.
  bool _pressed = false;
  int? _pressPointer;
  int? _buttonPointer;
  Offset _pressFrom = Offset.zero;
  // A tap outside leaves the field; a scroll does not.
  late final _outsideTap = NeoOutsideTap(() {
    if (mounted && _focusNode.hasFocus) _focusNode.unfocus();
  });
  Set<String> _translateLabels = const {};
  // Kept: a new menu builder or magnifier makes EditableText recreate its
  // selection overlay, which hides the handles.
  final TextMagnifierConfiguration _magnifier = NeoTextMagnifier.configuration;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  EditableTextState? get _editable => editableTextKey.currentState;

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => true;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void initState() {
    super.initState();
    _focusNode
      ..canRequestFocus = widget.enabled
      ..addListener(_focusChanged);
    unawaited(_loadTranslateLabels());
  }

  Widget _buildContextMenu(BuildContext context, EditableTextState state) =>
      neoContextMenuBuilder(context, state, translateLabels: _translateLabels);

  // The translate items of the menu, as EditableText lists the text actions
  // of apps once per field.
  Future<void> _loadTranslateLabels() async {
    final actions = await DefaultProcessTextService().queryTextActions();
    if (!mounted) return;
    _translateLabels = {
      for (final action in actions.where(neoIsTranslateAction).take(1))
        action.label,
    };
  }

  @override
  void didUpdateWidget(NeoTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      } else if (oldWidget.controller != null) {
        // Keep the text the field showed.
        _ownController = TextEditingController.fromValue(
          oldWidget.controller!.value,
        );
      }
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_focusChanged);
      if (widget.focusNode != null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_focusChanged);
    }
    _focusNode.canRequestFocus = widget.enabled;
    if (!widget.enabled) _hovered = false;
  }

  @override
  void dispose() {
    _cursorHandleTimer?.cancel();
    _focusNode.removeListener(_focusChanged);
    _ownFocusNode?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  void _focusChanged() => setState(() {});

  void _pointerDown(PointerDownEvent event) {
    if (event.pointer == _buttonPointer || _pressPointer != null) return;
    // A field that already has the focus takes a tap without a press.
    if (_focusNode.hasFocus) return;
    _pressPointer = event.pointer;
    _pressFrom = event.position;
    setState(() => _pressed = true);
  }

  void _pointerMove(PointerMoveEvent event) {
    if (event.pointer != _pressPointer) return;
    final moved = (event.position - _pressFrom).distance;
    if (moved > computeHitSlop(event.kind, null)) _letGo(event);
  }

  void _letGo(PointerEvent event) {
    if (event.pointer == _buttonPointer) _buttonPointer = null;
    if (event.pointer != _pressPointer) return;
    _pressPointer = null;
    setState(() => _pressed = false);
  }

  Set<WidgetState> get _states => {
    if (!widget.enabled) WidgetState.disabled,
    if (widget.enabled && _hovered) WidgetState.hovered,
    if (widget.enabled && _focusNode.hasFocus) WidgetState.focused,
    if (widget.error != null) WidgetState.error,
  };

  void _handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final show = _shouldShowHandles(cause);
    if (show != _showSelectionHandles) {
      setState(() => _showSelectionHandles = show);
    }
    // The handle under a lone cursor goes with the fourth blink without a
    // change; Flutter would leave it there. Moving it starts again.
    _cursorHandleTimer?.cancel();
    if (show && selection.isCollapsed) {
      _cursorHandleTimer = Timer(NeoTextField.cursorHandleTimeout, () {
        if (mounted) setState(() => _showSelectionHandles = false);
      });
    }
    if (cause == SelectionChangedCause.longPress) {
      _editable?.bringIntoView(selection.extent);
    }
    // Dragging a selection with a mouse hides the menu on desktops.
    if (cause == SelectionChangedCause.drag) {
      switch (defaultTargetPlatform) {
        case TargetPlatform.macOS:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          _editable?.hideToolbar();
        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.iOS:
          break;
      }
    }
  }

  // A tap on the handle under a lone cursor shows or hides the menu.
  void _handleSelectionHandleTapped() {
    if (_controller.selection.isCollapsed) _editable?.toggleToolbar();
  }

  // The same rules as Flutter's own fields (Material's `TextField`).
  bool _shouldShowHandles(SelectionChangedCause? cause) {
    if (!_gestures.shouldShowSelectionToolbar ||
        !_gestures.shouldShowSelectionHandles ||
        !widget.enabled) {
      return false;
    }
    if (cause == SelectionChangedCause.keyboard) return false;
    if (widget.readOnly && _controller.selection.isCollapsed) return false;
    if (cause == SelectionChangedCause.longPress ||
        cause == SelectionChangedCause.stylusHandwriting) {
      return true;
    }
    return _controller.text.isNotEmpty;
  }

  void _requestKeyboard() => _editable?.requestKeyboard();

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    if (widget.enabled) _requestKeyboard();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoTextFieldStyle>([
      widget.style,
      neo.textField,
      neoTextFieldDefaults(neo),
    ]);
    final states = _states;
    Color color(WidgetStateProperty<Color?>? Function(NeoTextFieldStyle) get) =>
        layers.resolve(get, states);

    final foreground = color((s) => s.foregroundColor);
    final border = color((s) => s.borderColor);
    final iconColor = color((s) => s.iconColor);
    final background = color((s) => s.backgroundColor);
    final helperColor = color((s) => s.helperColor);
    final borderWidth = layers.value((s) => s.borderWidth);
    final iconSize = layers.value((s) => s.iconSize);
    final gap = layers.value((s) => s.gap);
    final padding = layers
        .value((s) => s.padding)
        .resolve(Directionality.of(context));
    final textStyle = layers
        .value((s) => s.textStyle)
        .copyWith(color: foreground);
    final helperStyle = layers
        .value((s) => s.helperStyle)
        .copyWith(color: helperColor);
    final minHeight = layers.value((s) => s.minHeight);
    final restingShadow = layers.resolve((s) => s.shadowOffset, const {});
    final multiline = widget.maxLines != 1;
    final iconTheme = IconThemeData(color: iconColor, size: iconSize);
    final maxLength = widget.maxLength;
    // A prefix or suffix of a multiline field sits by the first line.
    Widget side(Widget child) => multiline
        ? Padding(
            padding: EdgeInsets.only(top: padding.top),
            child: child,
          )
        : child;

    final editable = EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      onTapOutside: _outsideTap.down,
      onTapUpOutside: _outsideTap.up,
      readOnly: widget.readOnly || !widget.enabled,
      obscureText: widget.obscureText && !_revealed,
      obscuringCharacter: widget.obscuringCharacter,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      style: textStyle,
      textAlign: widget.textAlign,
      keyboardType:
          widget.keyboardType ??
          (multiline ? TextInputType.multiline : TextInputType.text),
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      autofocus: widget.autofocus,
      inputFormatters: [
        ...?widget.inputFormatters,
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onSelectionChanged: _handleSelectionChanged,
      cursorColor: layers.value((s) => s.cursorColor),
      backgroundCursorColor: neo.colors.onSurfaceMuted,
      cursorWidth: neo.metrics.borderWidthThin,
      selectionColor: layers.value((s) => s.selectionColor),
      // Flutter's default, BoxWidthStyle.max, widens the box of a line's
      // last word to the longest line, and the end handle goes with it.
      selectionWidthStyle: BoxWidthStyle.tight,
      selectionControls: widget.enabled
          ? NeoTextSelectionControls(
              color: layers.value((s) => s.handleColor),
              borderColor: neo.colors.border,
              cursorWidth: neo.metrics.borderWidthThin,
            )
          : null,
      contextMenuBuilder: _buildContextMenu,
      magnifierConfiguration: _magnifier,
      showSelectionHandles: _showSelectionHandles,
      onSelectionHandleTapped: _handleSelectionHandleTapped,
      rendererIgnoresPointer: true,
      scrollPadding: widget.scrollPadding,
    );

    final hint = widget.hint;
    final input = ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => Stack(
        children: [
          if (hint != null && _controller.text.isEmpty)
            IgnorePointer(
              child: ExcludeSemantics(
                child: Text(
                  hint,
                  style: textStyle.copyWith(color: color((s) => s.hintColor)),
                  textAlign: widget.textAlign,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          child!,
        ],
      ),
      child: editable,
    );

    final clearLabel = widget.clearLabel;
    final canClear = clearLabel != null && widget.enabled && !widget.readOnly;
    final revealLabel = widget.revealLabel;
    final canReveal = revealLabel != null && widget.obscureText;
    final suffix = widget.suffix;

    Widget button({
      required String label,
      required IconData glyph,
      required VoidCallback onPressed,
      bool? toggled,
    }) => Padding(
      // By the first line of a multiline field.
      padding: EdgeInsets.only(
        top: multiline
            ? (padding.top - _FieldButton.margin).clamp(0, double.infinity)
            : 0,
      ),
      child: _FieldButton(
        onPointerDown: (pointer) => _buttonPointer = pointer,
        label: label,
        glyph: glyph,
        toggled: toggled,
        enabled: widget.enabled,
        color: iconColor,
        size: iconSize,
        onPressed: onPressed,
      ),
    );

    Widget box = NeoSurface(
      // The focus ring of the kit, as on every control.
      focused: states.contains(WidgetState.focused),
      pressed: _pressed && widget.enabled,
      color: background,
      borderColor: border,
      shadowColor: color((s) => s.shadowColor),
      shadowOffset: layers.resolve((s) => s.shadowOffset, states),
      shadowSpace: restingShadow,
      borderWidth: borderWidth,
      radius: layers.value((s) => s.radius),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (minHeight - 2 * borderWidth).clamp(0, double.infinity),
        ),
        // Only the text has the vertical padding: the clear button may be
        // as high as the inside of the box without making it grow when it
        // appears.
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final showClear = canClear && _controller.text.isNotEmpty;
            // A button at the end reaches the inside of the border, as the
            // delete zone of a chip does, so its mark lines up with the
            // padding of the text.
            final buttonLast = suffix == null && (showClear || canReveal);
            return Padding(
              padding: EdgeInsets.only(
                left: padding.left,
                right: buttonLast ? 0 : padding.right,
              ),
              child: IconTheme(
                data: iconTheme,
                child: DefaultTextStyle.merge(
                  style: textStyle,
                  child: Row(
                    crossAxisAlignment: multiline
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      if (widget.prefix case final prefix?) ...[
                        side(prefix),
                        SizedBox(width: neo.spacing.xs),
                      ],
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: padding.top,
                            bottom: padding.bottom,
                          ),
                          child: input,
                        ),
                      ),
                      if (showClear)
                        button(
                          label: clearLabel,
                          glyph: NeoIcons.close,
                          onPressed: _clear,
                        ),
                      if (canReveal)
                        button(
                          label: revealLabel,
                          glyph: _revealed
                              ? NeoIcons.visibilityOff
                              : NeoIcons.visibility,
                          toggled: _revealed,
                          onPressed: () =>
                              setState(() => _revealed = !_revealed),
                        ),
                      if (suffix != null) ...[
                        SizedBox(width: neo.spacing.xs),
                        side(suffix),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    box = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _pointerDown,
      onPointerMove: _pointerMove,
      onPointerUp: _letGo,
      onPointerCancel: _letGo,
      child: box,
    );
    box = _gestures.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: box,
    );
    box = MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.text : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: IgnorePointer(ignoring: !widget.enabled, child: box),
    );
    // Taps anywhere on the box, its buttons included, keep the focus; a tap
    // elsewhere does what Flutter's fields do.
    box = TextFieldTapRegion(child: box);
    // A menu of the field (suggestions) lies by the box.
    if (NeoFieldAnchor.maybeOf(context) case final anchor?) {
      box = CompositedTransformTarget(
        link: anchor.link,
        child: KeyedSubtree(key: anchor.boxKey, child: box),
      );
    }

    final label = widget.label;
    final below = widget.error ?? widget.helper;
    final hasHint = hint != null;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => Semantics(
        label: label ?? widget.semanticLabel,
        hint: [
          if (hasHint && _controller.text.isEmpty) hint,
          ?below,
        ].join('\n'),
        validationResult: widget.error != null
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        onTap: widget.enabled && !widget.readOnly
            ? () {
                if (!_controller.selection.isValid) {
                  _controller.selection = TextSelection.collapsed(
                    offset: _controller.text.length,
                  );
                }
                _requestKeyboard();
              }
            : null,
        child: child,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            ExcludeSemantics(
              child: Text(
                label,
                style: layers
                    .value((s) => s.labelStyle)
                    .copyWith(color: color((s) => s.labelColor)),
              ),
            ),
            SizedBox(height: gap),
          ],
          box,
          if (below != null || maxLength != null) ...[
            SizedBox(height: gap),
            ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(below ?? '', style: helperStyle)),
                  if (maxLength != null)
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: neo.spacing.xs,
                        ),
                        child: Text(
                          '${_controller.text.characters.length}/$maxLength',
                          style: helperStyle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Flutter's gestures for text, as Material's `TextField` uses them, plus
/// [NeoTextField.onTap].
class _NeoGestureBuilder extends TextSelectionGestureDetectorBuilder {
  _NeoGestureBuilder(this._state) : super(delegate: _state);

  final _NeoTextFieldState _state;

  @override
  void onUserTap() => _state.widget.onTap?.call();
}

/// A button inside the box: clear, or show and hide the text.
class _FieldButton extends StatelessWidget {
  const _FieldButton({
    required this.onPointerDown,
    required this.label,
    required this.glyph,
    required this.toggled,
    required this.enabled,
    required this.color,
    required this.size,
    required this.onPressed,
  });

  final String label;
  final IconData glyph;
  final bool? toggled;
  final bool enabled;
  final Color color;
  final double size;
  final VoidCallback onPressed;

  /// Called first with a pointer that goes down on the button, so the
  /// field does not press with it.
  final ValueChanged<int> onPointerDown;

  /// Width and height of the tap zone: the inside of a default field.
  static const double zone = 40;

  /// Space between the top of the zone and the top of a line of text.
  static const double margin = 8;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    // The icon keeps its color: only keyboard focus shows, as an outline
    // of a square the icon size plus a margin.
    final square = size + 8;
    final interaction = NeoInteraction(
      onPressed: enabled ? onPressed : null,
      semanticLabel: label,
      excludeSemantics: true,
      toggled: toggled,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states) => SizedBox.square(
        dimension: zone,
        child: Center(
          child: SizedBox.square(
            dimension: square,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: states.contains(WidgetState.focused)
                    ? Border.all(
                        color: neo.colors.focus,
                        width: neo.metrics.borderWidthThin,
                      )
                    : null,
              ),
              child: Center(
                child: Icon(glyph, size: size, color: color),
              ),
            ),
          ),
        ),
      ),
    );
    return Listener(
      onPointerDown: (event) => onPointerDown(event.pointer),
      child: interaction,
    );
  }
}

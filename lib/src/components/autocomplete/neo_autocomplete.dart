import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/menu/menu_core.dart';
import 'package:neobrutalism/src/components/text_field/neo_text_field.dart';
import 'package:neobrutalism/src/components/text_field/text_field_defaults.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/theme/menu/neo_menu_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/text_field/neo_text_field_style.dart';

/// A [NeoTextField] that suggests options as one types, in the menu of
/// `NeoSelect` below the field (above it when there is more room there).
///
/// [optionsBuilder] gives the options for the text; the menu shows them
/// while the field has the focus and there are some. A tap on one, or
/// Enter on the highlighted one, puts its text from
/// [displayStringForOption] in the field and calls [onSelected]; the menu
/// then hides until the text changes. The arrow keys move the highlight,
/// which shows with a keyboard (on touch screens nothing is highlighted
/// and the keyboard's action button submits the field); Escape hides the
/// menu. The focus stays in the field throughout, and the menu follows
/// it as the page scrolls.
///
/// The field takes the usual [NeoTextField] properties; [style] styles it
/// and [menuStyle] the menu, over `NeoThemeData.textField` and
/// `NeoThemeData.menu`.
class NeoAutocomplete<T extends Object> extends StatefulWidget {
  /// Creates a field with suggestions.
  const NeoAutocomplete({
    required this.optionsBuilder,
    super.key,
    this.displayStringForOption = defaultStringForOption,
    this.onSelected,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.suffix,
    this.clearLabel,
    this.semanticLabel,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.menuStyle,
  });

  /// The options for the text in the field; none hides the menu.
  final Iterable<T> Function(String text) optionsBuilder;

  /// The text of an option, in the menu and in the field once chosen.
  final String Function(T option) displayStringForOption;

  /// Called with an option when it is chosen.
  final ValueChanged<T>? onSelected;

  /// See [NeoTextField.controller].
  final TextEditingController? controller;

  /// See [NeoTextField.focusNode].
  final FocusNode? focusNode;

  /// See [NeoTextField.label].
  final String? label;

  /// See [NeoTextField.hint].
  final String? hint;

  /// See [NeoTextField.helper].
  final String? helper;

  /// See [NeoTextField.error].
  final String? error;

  /// See [NeoTextField.prefix].
  final Widget? prefix;

  /// See [NeoTextField.suffix].
  final Widget? suffix;

  /// See [NeoTextField.clearLabel].
  final String? clearLabel;

  /// See [NeoTextField.semanticLabel].
  final String? semanticLabel;

  /// See [NeoTextField.enabled].
  final bool enabled;

  /// See [NeoTextField.autofocus].
  final bool autofocus;

  /// See [NeoTextField.keyboardType].
  final TextInputType? keyboardType;

  /// See [NeoTextField.textInputAction].
  final TextInputAction? textInputAction;

  /// See [NeoTextField.textCapitalization].
  final TextCapitalization textCapitalization;

  /// See [NeoTextField.autocorrect].
  final bool autocorrect;

  /// See [NeoTextField.enableSuggestions].
  final bool enableSuggestions;

  /// See [NeoTextField.autofillHints].
  final Iterable<String>? autofillHints;

  /// See [NeoTextField.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// See [NeoTextField.onChanged].
  final ValueChanged<String>? onChanged;

  /// See [NeoTextField.onSubmitted].
  final ValueChanged<String>? onSubmitted;

  /// Overrides the theme's text field style for the field.
  final NeoTextFieldStyle? style;

  /// Overrides the theme's menu style for the menu.
  final NeoMenuStyle? menuStyle;

  /// The default [displayStringForOption]: the option's `toString()`.
  static String defaultStringForOption(Object option) => option.toString();

  @override
  State<NeoAutocomplete<T>> createState() => _NeoAutocompleteState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _NeoAutocompleteState<T extends Object>
    extends State<NeoAutocomplete<T>> {
  final OverlayPortalController _menu = OverlayPortalController();
  // The field's box, without its label and helper.
  final GlobalKey _boxKey = GlobalKey();
  // The menu follows the field, also while the page scrolls.
  final LayerLink _link = LayerLink();
  final GlobalKey _highlightKey = GlobalKey();

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ??
      (_ownFocusNode ??= FocusNode(debugLabel: 'Autocomplete'));

  List<T> _options = const [];
  int _highlight = 0;
  // Hidden by Escape or a choice, until the text changes.
  bool _hidden = false;
  late String _text = _controller.text;
  Timer? _closing;

  bool get _keyboard =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  bool get _showing => _menu.isShowing;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textChanged);
    _focusNode.addListener(_update);
    FocusManager.instance.addHighlightModeListener(_modeChanged);
    _options = _build(_text);
  }

  @override
  void didUpdateWidget(NeoAutocomplete<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_textChanged);
      _controller.addListener(_textChanged);
      _text = _controller.text;
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_update);
      _focusNode.addListener(_update);
    }
    // The options may depend on what the builder captures.
    _options = _build(_text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_textChanged);
    _focusNode.removeListener(_update);
    FocusManager.instance.removeHighlightModeListener(_modeChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _closing?.cancel();
    super.dispose();
  }

  List<T> _build(String text) => widget.optionsBuilder(text).toList();

  void _modeChanged(FocusHighlightMode mode) {
    if (mounted && _showing) setState(() {});
  }

  void _textChanged() {
    final text = _controller.text;
    // A move of the cursor or the selection changes nothing.
    if (text == _text) return;
    _text = text;
    _hidden = false;
    _closing?.cancel();
    setState(() {
      _options = _build(text);
      _highlight = 0;
    });
    _update();
  }

  // Shows the menu when it has something to show, hides it otherwise.
  void _update() {
    if (!mounted) return;
    final show =
        widget.enabled &&
        _focusNode.hasFocus &&
        !_hidden &&
        _options.isNotEmpty;
    if (show == _showing) {
      if (show) setState(() {});
      return;
    }
    setState(show ? _menu.show : _menu.hide);
  }

  void _choose(T option, {bool late = false}) {
    final text = widget.displayStringForOption(option);
    _hidden = true;
    _text = text;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _options = _build(text);
    _highlight = 0;
    widget.onSelected?.call(option);
    // After a tap the menu waits a moment, so the option shows its press.
    _closing?.cancel();
    if (late) {
      _closing = Timer(context.neo.motion.pressHold, _update);
    } else {
      _update();
    }
  }

  void _move(int by) {
    if (_options.isEmpty) return;
    setState(() {
      _highlight = (_highlight + by) % _options.length;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _highlightKey.currentContext;
      if (context != null && context.mounted) {
        Scrollable.ensureVisible(context, alignment: 0.5);
      }
    });
  }

  void _dismiss() {
    _hidden = true;
    _update();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final menuStyle = NeoStyleLayers<NeoMenuStyle>([
      widget.menuStyle,
      neo.menu,
      neoMenuDefaults(neo),
    ]);

    final field = NeoTextField(
      controller: _controller,
      focusNode: _focusNode,
      label: widget.label,
      hint: widget.hint,
      helper: widget.helper,
      error: widget.error,
      prefix: widget.prefix,
      suffix: widget.suffix,
      clearLabel: widget.clearLabel,
      semanticLabel: widget.semanticLabel,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: widget.style,
    );

    return OverlayPortal(
      controller: _menu,
      overlayChildBuilder: (context) => _buildMenu(context, menuStyle),
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowDown): _NextOptionIntent(),
          SingleActivator(LogicalKeyboardKey.arrowUp): _PreviousOptionIntent(),
          SingleActivator(LogicalKeyboardKey.enter): _ChooseOptionIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter):
              _ChooseOptionIntent(),
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        // Each acts only while the menu shows: otherwise the keys go on to
        // the field (the cursor, submitting) and the page.
        child: Actions(
          actions: {
            _NextOptionIntent: _WhileShowing<_NextOptionIntent>(
              () => _showing,
              (_) => _move(1),
            ),
            _PreviousOptionIntent: _WhileShowing<_PreviousOptionIntent>(
              () => _showing,
              (_) => _move(-1),
            ),
            _ChooseOptionIntent: _WhileShowing<_ChooseOptionIntent>(
              () => _showing && _keyboard,
              (_) => _choose(_options[_highlight]),
            ),
            DismissIntent: _WhileShowing<DismissIntent>(
              () => _showing,
              (_) => _dismiss(),
            ),
          },
          child: NeoFieldAnchor(boxKey: _boxKey, link: _link, child: field),
        ),
      ),
    );
  }

  Widget _buildMenu(BuildContext context, NeoStyleLayers<NeoMenuStyle> style) {
    final fieldBox = _boxKey.currentContext?.findRenderObject();
    final overlayBox = Overlay.of(context).context.findRenderObject();
    if (fieldBox is! RenderBox ||
        overlayBox is! RenderBox ||
        !fieldBox.hasSize ||
        !overlayBox.hasSize) {
      return const SizedBox.shrink();
    }
    final top = fieldBox.localToGlobal(Offset.zero, ancestor: overlayBox).dy;
    final media = MediaQuery.of(context);
    final margin = media.padding + media.viewInsets;
    final gap = style.value((s) => s.gap);
    final keyboard = _keyboard;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        child: NeoMenuPlacement(
          anchor: Size.copy(fieldBox.size),
          gap: gap,
          maxHeight: style.value((s) => s.maxHeight),
          below:
              overlayBox.size.height -
              margin.bottom -
              top -
              fieldBox.size.height -
              gap,
          above: top - gap - margin.top,
          // Taps on the menu belong to the field: it keeps the focus.
          child: TextFieldTapRegion(
            child: NeoMenuPanel(
              style: style,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _options.length; i++)
                    _option(style, i, highlighted: keyboard && i == _highlight),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _option(
    NeoStyleLayers<NeoMenuStyle> style,
    int index, {
    required bool highlighted,
  }) {
    final option = _options[index];
    final label = widget.displayStringForOption(option);
    // The options never take the focus: it stays in the field.
    return ExcludeFocus(
      key: index == _highlight ? _highlightKey : null,
      child: NeoInteraction(
        onPressed: () => _choose(option, late: true),
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states) => NeoMenuItemView(
          style: style,
          // The highlighted option looks as a focused item.
          states: highlighted ? {...states, WidgetState.focused} : states,
          label: label,
        ),
      ),
    );
  }
}

class _NextOptionIntent extends Intent {
  const _NextOptionIntent();
}

class _PreviousOptionIntent extends Intent {
  const _PreviousOptionIntent();
}

class _ChooseOptionIntent extends Intent {
  const _ChooseOptionIntent();
}

/// An action enabled only while [enabled] says so; otherwise its key goes
/// on to the widgets above.
class _WhileShowing<I extends Intent> extends Action<I> {
  _WhileShowing(this.enabled, this.onInvoke);

  final bool Function() enabled;
  final void Function(I intent) onInvoke;

  @override
  bool isEnabled(I intent) => enabled();

  @override
  Object? invoke(I intent) {
    onInvoke(intent);
    return null;
  }
}

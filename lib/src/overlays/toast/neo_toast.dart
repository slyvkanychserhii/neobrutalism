import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/button_core.dart';
import 'package:neobrutalism/src/components/button/neo_button.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/primitives/neo_interaction.dart';
import 'package:neobrutalism/src/primitives/neo_surface.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';
import 'package:neobrutalism/src/theme/toast/neo_toast_style.dart';

/// What a [NeoToast] tells: it picks the default colors and icon.
enum NeoToastKind {
  /// Neutral news, on the surface colors.
  info,

  /// Something worked, on `NeoColors.success`.
  success,

  /// Something needs care, on `NeoColors.warning`.
  warning,

  /// Something failed, on `NeoColors.danger`.
  danger,
}

/// A short message in a bordered box with a hard shadow: an icon for its
/// [kind], the [message], an optional action and a close button.
///
/// Usually shown with [showNeoToast], which places it at the bottom of the
/// screen and closes it after a while; it can also be placed by hand.
/// Screen readers announce it when it appears.
class NeoToast extends StatelessWidget {
  /// Creates a toast.
  const NeoToast({
    required this.message,
    super.key,
    this.kind = NeoToastKind.info,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onClose,
    this.closeLabel = 'Close',
    this.style,
  });

  /// The text.
  final String message;

  /// What the toast tells; picks the default colors and icon.
  final NeoToastKind kind;

  /// Replaces the icon of [kind]; `SizedBox.shrink()` for none.
  final Widget? icon;

  /// Label of the action button, shown when [onAction] is given too.
  final String? actionLabel;

  /// Called when the action button is pressed.
  final VoidCallback? onAction;

  /// Called when the close button is pressed; without it there is none.
  final VoidCallback? onClose;

  /// Label of the close button for screen readers.
  final String closeLabel;

  /// Overrides the theme's toast style.
  final NeoToastStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoToastStyle>([
      style,
      neo.toast,
      neoToastDefaults(neo, kind),
    ]);
    final foreground = layers.value((s) => s.foregroundColor);
    final gap = layers.value((s) => s.gap);
    final action = actionLabel;
    return Semantics(
      container: true,
      liveRegion: true,
      child: NeoSurface(
        color: layers.value((s) => s.backgroundColor),
        foregroundColor: foreground,
        borderColor: layers.value((s) => s.borderColor),
        shadowColor: layers.value((s) => s.shadowColor),
        shadowOffset: layers.value((s) => s.shadowOffset),
        borderWidth: layers.value((s) => s.borderWidth),
        radius: layers.value((s) => s.radius),
        padding: layers.value((s) => s.padding),
        child: IconTheme.merge(
          data: IconThemeData(
            color: foreground,
            size: layers.value((s) => s.iconSize),
          ),
          child: Row(
            children: [
              icon ?? Icon(_icons[kind]),
              SizedBox(width: gap),
              Expanded(
                child: Text(
                  message,
                  style: layers
                      .value((s) => s.textStyle)
                      .copyWith(color: foreground),
                ),
              ),
              if (action != null && onAction != null) ...[
                SizedBox(width: gap),
                NeoButton.secondary(
                  label: action,
                  size: NeoButtonSize.small,
                  onPressed: onAction,
                ),
              ],
              if (onClose != null) ...[
                SizedBox(width: gap),
                // A bare icon in the toast's colors: a boxed button's
                // shadow would vanish on a dark toast.
                NeoInteraction(
                  onPressed: onClose,
                  semanticLabel: closeLabel,
                  excludeSemantics: true,
                  builder: (context, states) => NeoSurface(
                    focused: states.contains(WidgetState.focused),
                    color: const Color(0x00000000),
                    borderWidth: 0,
                    shadowOffset: Offset.zero,
                    child: SizedBox.square(
                      dimension: neo.metrics.minTapTarget,
                      child: const Icon(NeoIcons.close),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static const Map<NeoToastKind, IconData> _icons = {
    NeoToastKind.info: NeoIcons.info,
    NeoToastKind.success: NeoIcons.checkCircle,
    NeoToastKind.warning: NeoIcons.warning,
    NeoToastKind.danger: NeoIcons.error,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(EnumProperty<NeoToastKind>('kind', kind))
      ..add(StringProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeoToastStyle>('style', style, defaultValue: null),
      );
  }
}

/// Why a toast shown by [showNeoToast] closed.
enum NeoToastClosedReason {
  /// Its time ran out.
  timeout,

  /// Its action was pressed.
  action,

  /// Its close button was pressed, or it was swiped away.
  dismissed,

  /// [NeoToastController.close] was called, or another toast replaced it.
  closed,
}

/// Controls a toast shown by [showNeoToast].
class NeoToastController {
  NeoToastController._(this._close);

  final void Function(NeoToastClosedReason) _close;
  final Completer<NeoToastClosedReason> _closed = Completer();

  /// Completes with the reason once the toast starts to leave.
  Future<NeoToastClosedReason> get closed => _closed.future;

  /// Whether the toast is still shown.
  bool get isShowing => !_closed.isCompleted;

  /// Closes the toast, if it is still shown.
  void close() => _close(NeoToastClosedReason.closed);
}

final Expando<NeoToastController> _current = Expando();

/// Shows a [NeoToast] at the bottom of the screen, above the keyboard and
/// the system's padding, and returns its controller.
///
/// One toast shows at a time: a new one replaces the one shown in the
/// same overlay. It slides in, and closes after [duration], when its
/// action or close button is pressed, or when swiped sideways. The time
/// does not run while a pointer is over it, nor, when it has an action,
/// while a screen reader is on, so that the action can be reached.
NeoToastController showNeoToast(
  BuildContext context, {
  required String message,
  NeoToastKind kind = NeoToastKind.info,
  Widget? icon,
  String? actionLabel,
  VoidCallback? onAction,
  bool showClose = true,
  String closeLabel = 'Close',
  Duration duration = const Duration(seconds: 4),
  NeoToastStyle? style,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _current[overlay]?.close();
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  final key = GlobalKey<_ToastHostState>();
  late final OverlayEntry entry;
  late final NeoToastController controller;
  controller = NeoToastController._((reason) {
    if (!controller.isShowing) return;
    controller._closed.complete(reason);
    if (_current[overlay] == controller) _current[overlay] = null;
    final host = key.currentState;
    if (host == null) {
      entry
        ..remove()
        ..dispose();
    } else {
      host.leave();
    }
  });
  entry = OverlayEntry(
    builder: (context) => themes.wrap(
      _ToastHost(
        key: key,
        duration: duration,
        holdForReader: onAction != null,
        onTimeout: () => controller._close(NeoToastClosedReason.timeout),
        onSwiped: () => controller._close(NeoToastClosedReason.dismissed),
        onGone: () => entry
          ..remove()
          ..dispose(),
        style: style,
        child: NeoToast(
          message: message,
          kind: kind,
          icon: icon,
          actionLabel: actionLabel,
          onAction: onAction == null
              ? null
              : () {
                  controller._close(NeoToastClosedReason.action);
                  onAction();
                },
          onClose: showClose
              ? () => controller._close(NeoToastClosedReason.dismissed)
              : null,
          closeLabel: closeLabel,
          style: style,
        ),
      ),
    ),
  );
  _current[overlay] = controller;
  overlay.insert(entry);
  return controller;
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.duration,
    required this.holdForReader,
    required this.onTimeout,
    required this.onSwiped,
    required this.onGone,
    required this.style,
    required this.child,
    super.key,
  });

  final Duration duration;
  final bool holdForReader;
  final VoidCallback onTimeout;
  final VoidCallback onSwiped;
  final VoidCallback onGone;
  final NeoToastStyle? style;
  final Widget child;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);
  final Object _key = Object();
  Timer? _timer;
  bool _hovered = false;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final neo = context.neo;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _motion.duration = still ? Duration.zero : neo.motion.standard;
    if (_motion.isDismissed && !_leaving) _motion.forward();
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    final reader = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    if (_leaving || _hovered || (reader && widget.holdForReader)) return;
    _timer = Timer(widget.duration, widget.onTimeout);
  }

  void leave() {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    _motion.reverse().whenCompleteOrCancel(() {
      if (mounted) widget.onGone();
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoToastStyle>([
      widget.style,
      neo.toast,
      neoToastDefaults(neo, NeoToastKind.info),
    ]);
    final media = MediaQuery.of(context);
    final margin = layers
        .value((s) => s.margin)
        .resolve(Directionality.of(context));
    final curved = CurvedAnimation(
      parent: _motion,
      curve: neo.motion.emphasizedCurve,
      reverseCurve: neo.motion.curve,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin.left + media.padding.left,
        margin.top + media.padding.top,
        margin.right + media.padding.right,
        margin.bottom + math.max(media.viewInsets.bottom, media.padding.bottom),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: layers.value((s) => s.maxWidth),
          ),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(curved),
              child: MouseRegion(
                onEnter: (_) {
                  _hovered = true;
                  _restartTimer();
                },
                onExit: (_) {
                  _hovered = false;
                  _restartTimer();
                },
                child: Dismissible(
                  key: ValueKey(_key),
                  onDismissed: (_) {
                    _leaving = true;
                    widget.onSwiped();
                    widget.onGone();
                  },
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The built-in toast style for [neo] and [kind].
@visibleForTesting
NeoToastStyle neoToastDefaults(NeoThemeData neo, NeoToastKind kind) {
  final c = neo.colors;
  final m = neo.metrics;
  final s = neo.spacing;
  final (background, foreground) = switch (kind) {
    NeoToastKind.info => (c.surface, c.onSurface),
    NeoToastKind.success => (c.success, c.onSuccess),
    NeoToastKind.warning => (c.warning, c.onWarning),
    NeoToastKind.danger => (c.danger, c.onDanger),
  };
  return NeoToastStyle(
    backgroundColor: background,
    foregroundColor: foreground,
    borderColor: c.border,
    shadowColor: c.shadow,
    shadowOffset: m.shadowOffsetSmall,
    borderWidth: m.borderWidth,
    radius: m.radius,
    padding: EdgeInsets.symmetric(horizontal: s.md, vertical: s.sm),
    margin: EdgeInsets.all(s.md),
    maxWidth: 560,
    gap: s.sm,
    iconSize: 24,
    textStyle: neo.typography.bodyStrong,
  );
}

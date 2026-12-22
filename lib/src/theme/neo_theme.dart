import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';

/// Provides a [NeoThemeData] to its subtree.
///
/// Widgets below rebuild only when the theme changes by value: rebuilding
/// the app with an equal theme rebuilds nothing.
///
/// Nest a `NeoTheme` to restyle part of the tree, for example
/// `NeoTheme(data: context.neo.copyWith(...), child: ...)`.
class NeoTheme extends InheritedTheme {
  /// Provides [data] to [child].
  const NeoTheme({required this.data, required super.child, super.key});

  /// The theme for the subtree.
  final NeoThemeData data;

  static final NeoThemeData _fallback = NeoThemeData.light();

  /// The nearest theme, or the default light theme when there is none, so
  /// components work without any setup.
  static NeoThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The nearest theme, or null when there is none.
  static NeoThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeoTheme>()?.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NeoTheme(data: data, child: child);

  @override
  bool updateShouldNotify(NeoTheme oldWidget) => data != oldWidget.data;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NeoThemeData>('data', data));
  }
}

/// Shorthand for [NeoTheme.of].
extension NeoThemeContext on BuildContext {
  /// The nearest [NeoThemeData]; see [NeoTheme.of].
  NeoThemeData get neo => NeoTheme.of(this);
}

/// Interpolates between two [NeoThemeData]s.
class NeoThemeDataTween extends Tween<NeoThemeData> {
  /// Creates a tween between [begin] and [end].
  NeoThemeDataTween({super.begin, super.end});

  @override
  NeoThemeData lerp(double t) => NeoThemeData.lerp(begin!, end!, t);
}

/// A [NeoTheme] that animates to a new [data] when it changes, for
/// example when switching between light and dark.
class AnimatedNeoTheme extends ImplicitlyAnimatedWidget {
  /// Animates the theme of [child] to [data].
  const AnimatedNeoTheme({
    required this.data,
    required this.child,
    super.key,
    super.duration = const Duration(milliseconds: 200),
    super.curve,
    super.onEnd,
  });

  /// The target theme.
  final NeoThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedNeoTheme> createState() =>
      _AnimatedNeoThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NeoThemeData>('data', data));
  }
}

class _AnimatedNeoThemeState extends AnimatedWidgetBaseState<AnimatedNeoTheme> {
  NeoThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (dynamic value) =>
                  NeoThemeDataTween(begin: value as NeoThemeData),
            )!
            as NeoThemeDataTween;
  }

  @override
  Widget build(BuildContext context) =>
      NeoTheme(data: _data!.evaluate(animation), child: widget.child);
}

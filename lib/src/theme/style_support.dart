import 'package:flutter/widgets.dart';

// Shared by the component styles. Not exported from the package.

/// [a] before the midpoint, [b] from it on.
T? lerpPick<T>(T? a, T? b, double t) => t < 0.5 ? a : b;

/// [lerp] when both sides have a value; otherwise switches at the
/// midpoint, since null means "use the next source", not zero.
T? lerpBoth<T extends Object>(
  T? a,
  T? b,
  double t,
  T? Function(T, T, double) lerp,
) => a == null || b == null ? lerpPick(a, b, t) : lerp(a, b, t);

/// Like [lerpBoth] for state properties, per state as well: a state that
/// resolves to null on one side switches at the midpoint.
WidgetStateProperty<T?>? lerpStates<T extends Object>(
  WidgetStateProperty<T?>? a,
  WidgetStateProperty<T?>? b,
  double t,
  T? Function(T, T, double) lerp,
) => a == null || b == null
    ? lerpPick(a, b, t)
    : WidgetStateProperty.lerp<T?>(
        a,
        b,
        t,
        (p, q, t) => p == null || q == null ? lerpPick(p, q, t) : lerp(p, q, t),
      );

/// [value] for every state but [WidgetState.disabled], which resolves to
/// null so the next source supplies the disabled look. Null for null.
WidgetStateProperty<T?>? enabledOnly<T>(T? value) =>
    value == null ? null : EnabledOnly<T>(value);

/// A value for every state but [WidgetState.disabled].
@immutable
class EnabledOnly<T> implements WidgetStateProperty<T?> {
  /// Creates the property.
  const EnabledOnly(this.value);

  /// The value when enabled.
  final T value;

  @override
  T? resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? null : value;

  @override
  bool operator ==(Object other) =>
      other is EnabledOnly<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'enabled: $value';
}

/// One value when enabled and another when disabled.
@immutable
class EnabledOr<T> implements WidgetStateProperty<T> {
  /// Creates the property.
  const EnabledOr(this.enabled, this.disabled);

  /// The value when enabled.
  final T enabled;

  /// The value when disabled.
  final T disabled;

  @override
  T resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? disabled : enabled;
}

/// The style sources of one component, strongest first; the last is the
/// complete defaults.
@immutable
class NeoStyleLayers<S extends Object> {
  /// Creates the sources.
  const NeoStyleLayers(this.layers);

  /// The sources, strongest first.
  final List<S?> layers;

  /// The first non-null value of a plain property.
  T value<T extends Object>(T? Function(S style) get) {
    for (final layer in layers) {
      if (layer == null) continue;
      final result = get(layer);
      if (result != null) return result;
    }
    throw StateError('The defaults define every property.');
  }

  /// The first non-null value of a state property for [states]. Resolves
  /// per state, so a source that returns null for a state falls through.
  T resolve<T extends Object>(
    WidgetStateProperty<T?>? Function(S style) get,
    Set<WidgetState> states,
  ) {
    for (final layer in layers) {
      if (layer == null) continue;
      final result = get(layer)?.resolve(states);
      if (result != null) return result;
    }
    throw StateError('The defaults define every state property.');
  }
}

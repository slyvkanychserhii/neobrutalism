import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/theme/avatar/neo_avatar_style.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';
import 'package:neobrutalism/src/theme/style_support.dart';

/// The sides of [NeoAvatar].
enum NeoAvatarSize {
  /// 36 a side, for list rows.
  small(36),

  /// 48 a side.
  medium(48),

  /// 72 a side, for a profile's header.
  large(72);

  const NeoAvatarSize(this.side);

  /// The avatar's side, its border included.
  final double side;
}

/// A square picture of a person: a photo from [image], else one or two
/// [initials], else an [icon], on the accent in a border.
///
/// When [image] fails to load, the initials or the icon show instead.
/// Screen readers read [semanticLabel] as an image.
///
/// The look comes from [style], then `NeoThemeData.avatar`, then defaults
/// derived from the theme.
class NeoAvatar extends StatelessWidget {
  /// Creates an avatar.
  const NeoAvatar({
    required this.semanticLabel,
    super.key,
    this.image,
    this.initials,
    this.icon = NeoIcons.person,
    this.size = NeoAvatarSize.medium,
    this.style,
  });

  /// Label for screen readers, usually the person's name.
  final String semanticLabel;

  /// A photo, covering the avatar.
  final ImageProvider? image;

  /// One or two letters, shown in capitals when there is no [image].
  final String? initials;

  /// The icon shown when there are neither [image] nor [initials].
  final IconData icon;

  /// The avatar's side.
  final NeoAvatarSize size;

  /// Overrides the theme's avatar style.
  final NeoAvatarStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final layers = NeoStyleLayers<NeoAvatarStyle>([
      style,
      neo.avatar,
      _defaults(neo),
    ]);
    final side = size.side;
    final borderWidth = layers.value((s) => s.borderWidth);
    final radius = layers.value((s) => s.radius);
    final foreground = layers.value((s) => s.foregroundColor);
    final initials = this.initials;

    final Widget fallback = initials == null || initials.isEmpty
        ? Icon(icon, size: side * 0.5, color: foreground)
        : Text(
            initials.toUpperCase(),
            // The letters fit the square: they do not grow with the text
            // scale.
            textScaler: TextScaler.noScaling,
            maxLines: 1,
            style: layers
                .value((s) => s.textStyle)
                .copyWith(color: foreground, fontSize: side * 0.42),
          );
    final image = this.image;
    final content = image == null
        ? Center(child: fallback)
        : Image(
            image: image,
            fit: BoxFit.cover,
            width: side,
            height: side,
            errorBuilder: (_, _, _) => Center(child: fallback),
          );

    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          color: layers.value((s) => s.backgroundColor),
          border: Border.all(
            color: layers.value((s) => s.borderColor),
            width: borderWidth,
          ),
          borderRadius: radius > 0 ? BorderRadius.circular(radius) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            math.max(0, radius - borderWidth),
          ),
          child: content,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(EnumProperty<NeoAvatarSize>('size', size));
  }
}

NeoAvatarStyle _defaults(NeoThemeData neo) {
  final c = neo.colors;
  final m = neo.metrics;
  return NeoAvatarStyle(
    backgroundColor: c.accent,
    foregroundColor: c.onAccent,
    borderColor: c.border,
    borderWidth: m.borderWidth,
    radius: m.radius,
    textStyle: neo.typography.title,
  );
}

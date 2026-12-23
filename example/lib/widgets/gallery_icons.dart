import 'package:flutter/widgets.dart';

/// A few Material Icons glyphs, without importing Material widgets.
abstract final class GalleryIcons {
  static const arrowForward = IconData(
    0xe09b,
    fontFamily: 'MaterialIcons',
    matchTextDirection: true,
  );
  static const add = IconData(0xe047, fontFamily: 'MaterialIcons');
  static const delete = IconData(0xe1b9, fontFamily: 'MaterialIcons');
  static const star = IconData(0xe5f9, fontFamily: 'MaterialIcons');
  static const favorite = IconData(0xe25b, fontFamily: 'MaterialIcons');
  static const settings = IconData(0xe57f, fontFamily: 'MaterialIcons');
  static const close = IconData(0xe16a, fontFamily: 'MaterialIcons');
  static const download = IconData(0xe201, fontFamily: 'MaterialIcons');
  static const search = IconData(0xe567, fontFamily: 'MaterialIcons');
}

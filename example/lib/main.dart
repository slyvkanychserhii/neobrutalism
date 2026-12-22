import 'package:flutter/widgets.dart';
// Imported only to prove the package resolves; components come next.
// ignore: unused_import
import 'package:neobrutalism/neobrutalism.dart';

void main() => runApp(const GalleryApp());

/// Component gallery. Deliberately a plain [WidgetsApp]: the package must
/// not need Material or Cupertino.
class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  static const _ink = Color(0xFF111111);
  static const _paper = Color(0xFFF4F1EA);

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'neobrutalism',
      color: _ink,
      debugShowCheckedModeBanner: false,
      builder: (context, _) => const ColoredBox(
        color: _paper,
        child: Center(
          child: Text(
            'NEOBRUTALISM',
            style: TextStyle(
              fontFamily: 'Oswald',
              package: 'neobrutalism',
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
      ),
    );
  }
}

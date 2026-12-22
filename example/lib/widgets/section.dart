import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';

/// A titled block of the gallery.
class GallerySection extends StatelessWidget {
  const GallerySection(this.title, {required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Padding(
      padding: EdgeInsets.only(bottom: neo.spacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: neo.typography.headline.copyWith(
              color: neo.colors.onBackground,
            ),
          ),
          SizedBox(height: neo.spacing.md),
          child,
        ],
      ),
    );
  }
}

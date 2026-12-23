import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoTabBar and NeoTabView.
class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _product = 0;
  int _folder = 0;
  int _month = 0;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );

    Widget page(String title, String text) => Padding(
      padding: EdgeInsets.only(top: s.md),
      child: NeoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: neo.typography.title),
            SizedBox(height: s.xs),
            Text(text),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Tabs',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeoTabBar(
                semanticLabel: 'Product',
                tabs: const [
                  NeoTab(label: 'Overview'),
                  NeoTab(label: 'Specs'),
                  NeoTab(label: 'Reviews'),
                ],
                selectedIndex: _product,
                onChanged: (i) => setState(() => _product = i),
              ),
              NeoTabView(
                selectedIndex: _product,
                children: [
                  page('Overview', 'A sturdy chair with a hard shadow.'),
                  page('Specs', 'Oak, 45 × 50 × 90 cm, 6 kg.'),
                  page('Reviews', 'Five stars: sits like a brick.'),
                ],
              ),
              SizedBox(height: s.xl),
              NeoTabBar(
                semanticLabel: 'Folders',
                tabs: const [
                  NeoTab(icon: NeoIcons.home, label: 'Home'),
                  NeoTab(icon: NeoIcons.notifications, label: 'Alerts'),
                  NeoTab(
                    icon: NeoIcons.settings,
                    label: 'Admin',
                    enabled: false,
                  ),
                ],
                selectedIndex: _folder,
                onChanged: (i) => setState(() => _folder = i),
              ),
              SizedBox(height: s.xl),
              NeoTabBar(
                semanticLabel: 'Month',
                scrollable: true,
                tabs: [for (final m in _months) NeoTab(label: m)],
                selectedIndex: _month,
                onChanged: (i) => setState(() => _month = i),
              ),
              SizedBox(height: s.xs),
              Text('Month: ${_months[_month]}', style: caption),
            ],
          ),
        ),
      ],
    );
  }
}

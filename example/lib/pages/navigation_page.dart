import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoTopBar, NeoTabBar, NeoTabView, NeoNavigationBar and NeoWizard.
class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _product = 0;
  int _folder = 0;
  int _month = 0;
  int _section = 0;
  int _step = 0;
  String _name = '';
  String _plan = 'Free';
  bool _signedUp = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  final _nameController = TextEditingController();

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

    const sections = ['Home', 'Alerts', 'Search', 'Profile'];

    void toast(String message) => showNeoToast(context, message: message);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Top bar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NeoTopBar(title: 'Today'),
              SizedBox(height: s.md),
              NeoTopBar(
                title: 'Order #1042',
                onBack: () => toast('Back'),
                actions: [
                  NeoIconButton(
                    icon: const Icon(NeoIcons.share),
                    semanticLabel: 'Share',
                    onPressed: () => toast('Share'),
                  ),
                  NeoMenuButton<String>(
                    semanticLabel: 'More',
                    onSelected: toast,
                    items: const [
                      NeoMenuItem(
                        value: 'Edit',
                        label: 'Edit',
                        icon: NeoIcons.edit,
                      ),
                      NeoMenuItem(
                        value: 'Duplicate',
                        label: 'Duplicate',
                        icon: NeoIcons.contentCopy,
                      ),
                      NeoMenuItem(
                        value: 'Archive',
                        label: 'Archive',
                        icon: NeoIcons.archive,
                        enabled: false,
                      ),
                      NeoMenuItem(
                        value: 'Deleted',
                        label: 'Delete',
                        icon: NeoIcons.delete,
                        destructive: true,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: s.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: NeoTopBar(
                  title: 'Notifications and preferences',
                  onBack: () => toast('Back'),
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          'Navigation bar',
          child: Center(
            // A phone's screen: the top bar, the page, the navigation bar.
            child: Container(
              width: 360,
              height: 320,
              decoration: BoxDecoration(
                color: neo.colors.background,
                border: Border.all(
                  color: neo.colors.border,
                  width: neo.metrics.borderWidth,
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: s.md),
                    child: NeoTopBar(
                      title: sections[_section],
                      actions: [
                        NeoIconButton(
                          icon: const Icon(NeoIcons.search),
                          semanticLabel: 'Search',
                          onPressed: () => toast('Search'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text('Nothing here yet', style: caption),
                    ),
                  ),
                  NeoNavigationBar(
                    semanticLabel: 'Main',
                    destinations: const [
                      NeoNavigationDestination(
                        icon: NeoIcons.home,
                        label: 'Home',
                      ),
                      NeoNavigationDestination(
                        icon: NeoIcons.notifications,
                        label: 'Alerts',
                        badge: NeoBadge.danger(count: 3),
                      ),
                      NeoNavigationDestination(
                        icon: NeoIcons.search,
                        label: 'Search',
                      ),
                      NeoNavigationDestination(
                        icon: NeoIcons.person,
                        label: 'Profile',
                      ),
                    ],
                    selectedIndex: _section,
                    onChanged: (i) => setState(() => _section = i),
                  ),
                ],
              ),
            ),
          ),
        ),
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
        GallerySection(
          'Wizard',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: _signedUp
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NeoNotice(
                        kind: NeoNoticeKind.success,
                        title: 'Signed up',
                        message: 'Welcome, $_name: the $_plan plan is yours.',
                      ),
                      SizedBox(height: s.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: NeoLinkButton(
                          label: 'Start again',
                          onPressed: () => setState(() {
                            _signedUp = false;
                            _step = 0;
                          }),
                        ),
                      ),
                    ],
                  )
                : NeoWizard(
                    currentStep: _step,
                    onStepChanged: (step) => setState(() => _step = step),
                    onFinish: () => setState(() => _signedUp = true),
                    finishLabel: 'Sign up',
                    steps: [
                      NeoWizardStep(
                        title: 'Name',
                        canContinue: _name.trim().isNotEmpty,
                        content: NeoTextField(
                          label: 'Your name',
                          helper: 'Next turns on once it is filled in',
                          controller: _nameController,
                          onChanged: (v) => setState(() => _name = v),
                        ),
                      ),
                      NeoWizardStep(
                        title: 'Plan',
                        content: NeoSegmentedControl<String>(
                          semanticLabel: 'Plan',
                          value: _plan,
                          onChanged: (v) => setState(() => _plan = v),
                          segments: const [
                            NeoSegment(value: 'Free', label: 'Free'),
                            NeoSegment(value: 'Pro', label: 'Pro'),
                            NeoSegment(value: 'Team', label: 'Team'),
                          ],
                        ),
                      ),
                      NeoWizardStep(
                        title: 'Review',
                        content: Text(
                          'Sign up as ${_name.trim()} on the $_plan plan.',
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

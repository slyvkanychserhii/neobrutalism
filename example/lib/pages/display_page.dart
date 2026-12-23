import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoListTile, NeoListGroup, NeoAvatar, NeoProgressBar,
/// NeoStepsProgress, NeoSpinner, NeoAccordion and NeoTooltip.
class DisplayPage extends StatefulWidget {
  const DisplayPage({super.key});

  @override
  State<DisplayPage> createState() => _DisplayPageState();
}

class _DisplayPageState extends State<DisplayPage> {
  bool _reminders = true;
  double _upload = 0.6;
  int _step = 1;

  static const _steps = 4;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    void toast(String message) => showNeoToast(context, message: message);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'List',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeoListGroup(
                title: 'Account',
                children: [
                  NeoListTile(
                    leading: const NeoAvatar(
                      semanticLabel: 'Ann Lee',
                      initials: 'AL',
                      size: NeoAvatarSize.small,
                    ),
                    title: 'Ann Lee',
                    subtitle: 'ann@example.com',
                    onTap: () => toast('Profile'),
                  ),
                  NeoListTile(
                    icon: NeoIcons.notifications,
                    title: 'Reminders',
                    subtitle: 'Every morning',
                    trailing: NeoSwitch(
                      value: _reminders,
                      onChanged: (v) => setState(() => _reminders = v),
                    ),
                  ),
                  NeoListTile(
                    icon: NeoIcons.language,
                    title: 'Language',
                    value: 'English',
                    onTap: () => toast('Language'),
                  ),
                  const NeoListTile(
                    icon: NeoIcons.help,
                    title: 'Help',
                    value: 'Soon',
                    enabled: false,
                  ),
                ],
              ),
              SizedBox(height: s.lg),
              NeoListGroup(
                children: [
                  NeoListTile(
                    icon: NeoIcons.logout,
                    title: 'Sign out',
                    onTap: () => toast('Signed out'),
                  ),
                  NeoListTile(
                    icon: NeoIcons.delete,
                    title: 'Delete account',
                    destructive: true,
                    onTap: () => toast('Deleted'),
                  ),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          'Avatars',
          child: Wrap(
            spacing: s.md,
            runSpacing: s.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: const [
              NeoAvatar(
                semanticLabel: 'Ann Lee',
                initials: 'AL',
                size: NeoAvatarSize.small,
              ),
              NeoAvatar(semanticLabel: 'Bob King', initials: 'BK'),
              NeoAvatar(
                semanticLabel: 'Cara Moss',
                initials: 'CM',
                size: NeoAvatarSize.large,
              ),
              NeoAvatar(semanticLabel: 'Guest', size: NeoAvatarSize.large),
            ],
          ),
        ),
        GallerySection(
          'Progress',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeoProgressBar(value: _upload, semanticLabel: 'Upload'),
              SizedBox(height: s.xs),
              NeoSlider(
                value: _upload,
                semanticLabel: 'Upload done',
                onChanged: (v) => setState(() => _upload = v),
              ),
              Text('Upload: ${(_upload * 100).round()}%', style: caption),
              SizedBox(height: s.lg),
              const NeoProgressBar(value: null, semanticLabel: 'Syncing'),
              SizedBox(height: s.xs),
              Text('Syncing, length unknown', style: caption),
              SizedBox(height: s.lg),
              NeoStepsProgress(
                total: _steps,
                current: _step,
                semanticLabel: 'Setup',
              ),
              SizedBox(height: s.sm),
              Row(
                children: [
                  NeoButton.secondary(
                    label: 'Back',
                    onPressed: _step > 0 ? () => setState(() => _step--) : null,
                  ),
                  SizedBox(width: s.sm),
                  NeoButton(
                    label: 'Next',
                    onPressed: _step < _steps
                        ? () => setState(() => _step++)
                        : null,
                  ),
                  SizedBox(width: s.md),
                  Expanded(
                    child: Text(
                      _step < _steps
                          ? 'Step ${_step + 1} of $_steps'
                          : 'All done',
                      style: caption,
                    ),
                  ),
                ],
              ),
              SizedBox(height: s.lg),
              Row(
                children: [
                  const NeoSpinner(semanticLabel: 'Loading'),
                  SizedBox(width: s.sm),
                  Text('Loading…', style: caption),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          'Accordion',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NeoAccordion(
                title: 'Shipping',
                subtitle: 'Two to five days',
                initiallyExpanded: true,
                child: Text('Free shipping on orders over 50 euros.'),
              ),
              SizedBox(height: s.sm),
              const NeoAccordion(
                title: 'Returns',
                leading: Icon(NeoIcons.help),
                child: Text('Send it back within 30 days, no questions.'),
              ),
              SizedBox(height: s.sm),
              const NeoAccordion(
                title: 'Gift wrap',
                subtitle: 'Not available yet',
                enabled: false,
                child: SizedBox.shrink(),
              ),
            ],
          ),
        ),
        GallerySection(
          'Tooltip',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  NeoTooltip(
                    message: 'Copy the link',
                    child: NeoIconButton(
                      icon: const Icon(NeoIcons.contentCopy),
                      semanticLabel: 'Copy',
                      onPressed: () => toast('Copied'),
                    ),
                  ),
                  SizedBox(width: s.sm),
                  NeoTooltip(
                    message: 'Edit the post',
                    child: NeoIconButton(
                      icon: const Icon(NeoIcons.edit),
                      semanticLabel: 'Edit',
                      onPressed: () => toast('Edit'),
                    ),
                  ),
                  SizedBox(width: s.sm),
                  NeoTooltip(
                    message: 'Share with friends',
                    preferBelow: false,
                    child: NeoIconButton(
                      icon: const Icon(NeoIcons.share),
                      semanticLabel: 'Share',
                      onPressed: () => toast('Share'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: s.xs),
              Text(
                'Rest the mouse on a button, or press and hold it',
                style: caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

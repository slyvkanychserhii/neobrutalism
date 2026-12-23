import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoCheckbox, NeoRadio and NeoSwitch.
class TogglesPage extends StatefulWidget {
  const TogglesPage({super.key});

  @override
  State<TogglesPage> createState() => _TogglesPageState();
}

class _TogglesPageState extends State<TogglesPage> {
  static const _toppings = ['Cheese', 'Mushrooms', 'Olives'];
  final _chosen = <String>{'Cheese'};
  bool _remember = true;
  String? _plan = 'Monthly';
  bool _wifi = true;
  bool _notifications = false;

  bool? get _all => _chosen.isEmpty
      ? false
      : _chosen.length == _toppings.length
      ? true
      : null;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Checkboxes',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoCheckbox(
                value: _remember,
                label: 'Remember me',
                onChanged: (v) => setState(() => _remember = v!),
              ),
              SizedBox(height: s.sm),
              NeoCheckbox(
                value: _all,
                tristate: true,
                label: 'All toppings',
                onChanged: (_) => setState(() {
                  // A partly checked parent checks everything.
                  if (_all ?? false) {
                    _chosen.clear();
                  } else {
                    _chosen.addAll(_toppings);
                  }
                }),
              ),
              for (final t in _toppings)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: s.xl),
                  child: NeoCheckbox(
                    value: _chosen.contains(t),
                    label: t,
                    onChanged: (v) =>
                        setState(() => v! ? _chosen.add(t) : _chosen.remove(t)),
                  ),
                ),
              SizedBox(height: s.sm),
              const NeoCheckbox(
                value: true,
                label: 'Disabled',
                onChanged: null,
              ),
            ],
          ),
        ),
        GallerySection(
          'Radios',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final plan in ['Monthly', 'Yearly', 'Lifetime'])
                NeoRadio<String>(
                  value: plan,
                  groupValue: _plan,
                  label: plan,
                  onChanged: (v) => setState(() => _plan = v),
                ),
              SizedBox(height: s.xs),
              Text('Plan: ${_plan ?? 'none'}', style: caption),
            ],
          ),
        ),
        GallerySection(
          'Switches',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoSwitch(
                value: _wifi,
                label: 'Wi-Fi',
                onChanged: (v) => setState(() => _wifi = v),
              ),
              SizedBox(height: s.sm),
              NeoSwitch(
                value: _notifications,
                label:
                    'Notifications, with a label long enough to wrap '
                    'onto a second line on a narrow screen',
                onChanged: (v) => setState(() => _notifications = v),
              ),
              SizedBox(height: s.sm),
              const NeoSwitch(value: false, label: 'Disabled', onChanged: null),
            ],
          ),
        ),
      ],
    );
  }
}

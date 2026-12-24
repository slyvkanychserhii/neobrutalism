import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoCheckbox, NeoRadio, NeoSwitch, NeoSegmentedControl and NeoSlider.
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
  String _period = 'week';
  String _view = 'list';
  double _volume = 0.4;
  double _rating = 3;
  NeoRangeValues _price = const NeoRangeValues(20, 60);
  double _minutes = 25;
  double _guests = 2;
  double _apples = 3;
  double _pears = 0;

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
              const NeoSwitch(value: true, label: 'Disabled', onChanged: null),
            ],
          ),
        ),
        GallerySection(
          'Segmented controls',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoSegmentedControl<String>(
                semanticLabel: 'Period',
                segments: const [
                  NeoSegment(value: 'day', label: 'Day'),
                  NeoSegment(value: 'week', label: 'Week'),
                  NeoSegment(value: 'month', label: 'Month'),
                ],
                value: _period,
                onChanged: (v) => setState(() => _period = v),
              ),
              SizedBox(height: s.xs),
              Text('Period: $_period', style: caption),
              SizedBox(height: s.md),
              NeoSegmentedControl<String>(
                semanticLabel: 'View',
                segments: const [
                  NeoSegment(
                    value: 'list',
                    icon: NeoIcons.viewList,
                    semanticLabel: 'List',
                  ),
                  NeoSegment(
                    value: 'grid',
                    icon: NeoIcons.gridView,
                    semanticLabel: 'Grid',
                  ),
                  NeoSegment(
                    value: 'map',
                    icon: NeoIcons.map,
                    label: 'Map',
                    enabled: false,
                  ),
                ],
                value: _view,
                onChanged: (v) => setState(() => _view = v),
              ),
              SizedBox(height: s.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: const SizedBox(
                  width: double.infinity,
                  child: NeoSegmentedControl<String>(
                    segments: [
                      NeoSegment(value: 'a', label: 'Stretched'),
                      NeoSegment(value: 'b', label: 'Disabled'),
                    ],
                    value: 'a',
                    onChanged: null,
                  ),
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          'Sliders',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Volume: ${(_volume * 100).round()}%', style: caption),
                NeoSlider(
                  value: _volume,
                  label: '${(_volume * 100).round()}%',
                  minLabel: '0%',
                  maxLabel: '100%',
                  semanticLabel: 'Volume',
                  onChanged: (v) => setState(() => _volume = v),
                ),
                SizedBox(height: s.sm),
                Text('Rating: ${_rating.round()} of 5', style: caption),
                NeoSlider(
                  value: _rating,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: '${_rating.round()}',
                  minLabel: '1',
                  maxLabel: '5',
                  semanticLabel: 'Rating',
                  semanticFormatterCallback: (v) => '${v.round()} of 5',
                  onChanged: (v) => setState(() => _rating = v),
                ),
                SizedBox(height: s.sm),
                Text(
                  'Price: \$${_price.start.round()} to \$${_price.end.round()}',
                  style: caption,
                ),
                NeoRangeSlider(
                  values: _price,
                  max: 100,
                  divisions: 20,
                  startLabel: '\$${_price.start.round()}',
                  endLabel: '\$${_price.end.round()}',
                  minLabel: r'$0',
                  maxLabel: r'$100',
                  startSemanticLabel: 'Lowest price',
                  endSemanticLabel: 'Highest price',
                  semanticFormatterCallback: (v) => '\$${v.round()}',
                  onChanged: (v) => setState(() => _price = v),
                ),
                SizedBox(height: s.sm),
                Text('Disabled', style: caption),
                const NeoSlider(value: 0.7, onChanged: null),
                SizedBox(height: s.xs),
                const NeoRangeSlider(
                  values: NeoRangeValues(0.3, 0.7),
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
        GallerySection(
          'Steppers',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NeoStepper(
                  label: 'Minutes',
                  value: _minutes,
                  step: 5,
                  min: 5,
                  max: 120,
                  onChanged: (v) => setState(() => _minutes = v),
                ),
                SizedBox(height: s.sm),
                NeoStepper(
                  label: 'Guests',
                  value: _guests,
                  min: 1,
                  max: 8,
                  format: (v) => v == 1 ? '1 guest' : '${v.round()} guests',
                  onChanged: (v) => setState(() => _guests = v),
                ),
                SizedBox(height: s.sm),
                const NeoStepper(label: 'Disabled', value: 3, onChanged: null),
                SizedBox(height: s.md),
                NeoListGroup(
                  title: 'Basket',
                  children: [
                    for (final (name, value, set) in [
                      ('Apples', _apples, (double v) => _apples = v),
                      ('Pears', _pears, (double v) => _pears = v),
                    ])
                      NeoListTile(
                        title: name,
                        trailing: NeoStepper.compact(
                          value: value,
                          min: 0,
                          max: 99,
                          semanticLabel: name,
                          onChanged: (v) => setState(() => set(v)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

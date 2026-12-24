import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoTextField, NeoAutocomplete, NeoSelect, the time and date fields.
class FieldsPage extends StatefulWidget {
  const FieldsPage({super.key});

  @override
  State<FieldsPage> createState() => _FieldsPageState();
}

class _FieldsPageState extends State<FieldsPage> {
  final _email = TextEditingController();
  final _readOnly = TextEditingController(text: 'Select and copy me');
  String? _emailError;
  String _search = '';

  final _phoneMask = NeoMaskFormatter('(###) ###-##-##');
  final _dateMask = NeoMaskFormatter('##.##.####');
  final _cardMask = NeoMaskFormatter('#### #### #### ####');
  String _phone = '';
  String _card = '';
  String? _country;
  String? _city;
  String? _size = 'm';
  String? _plan;
  NeoTimeOfDay? _wake = const NeoTimeOfDay(hour: 7, minute: 30);
  NeoTimeOfDay? _alarm;
  Duration _timer = const Duration(minutes: 25);
  Duration _workout = const Duration(hours: 1, minutes: 15);
  final DateTime _now = DateTime.now();
  late DateTime? _deadline = DateTime(_now.year, _now.month, _now.day + 3);
  DateTime? _birthday;
  late DateTime? _day = _deadline;

  @override
  void dispose() {
    _email.dispose();
    _readOnly.dispose();
    super.dispose();
  }

  void _checkEmail() => setState(() {
    final text = _email.text.trim();
    _emailError = text.isEmpty
        ? 'Required'
        : text.contains('@')
        ? null
        : 'Not an email';
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final caption = neo.typography.caption.copyWith(
      color: neo.colors.onSurfaceMuted,
    );
    Widget column(List<Widget> children) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: s.md),
            children[i],
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          'Text fields',
          child: column([
            NeoTextField(
              label: 'Email',
              hint: 'you@example.com',
              helper: 'Press Check, or Enter on a keyboard',
              controller: _email,
              error: _emailError,
              clearLabel: 'Clear email',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) {
                if (_emailError != null) setState(() => _emailError = null);
              },
              onSubmitted: (_) => _checkEmail(),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NeoButton(label: 'Check', onPressed: _checkEmail),
            ),
            const NeoTextField(
              label: 'Password',
              obscureText: true,
              revealLabel: 'Show password',
              clearLabel: 'Clear password',
            ),
            NeoTextField(
              hint: 'Search',
              prefix: const Icon(NeoIcons.search),
              clearLabel: 'Clear search',
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _search = v),
            ),
            Text(
              _search.isEmpty ? 'Nothing searched' : 'Searching: $_search',
              style: caption,
            ),
          ]),
        ),
        GallerySection(
          'Autocomplete',
          child: column([
            NeoAutocomplete<String>(
              label: 'City',
              hint: 'Start typing a city',
              helper: 'Arrows and Enter work with a keyboard',
              prefix: const Icon(NeoIcons.search),
              clearLabel: 'Clear',
              optionsBuilder: (text) {
                final query = text.trim().toLowerCase();
                if (query.isEmpty) return const [];
                return _cities.where((c) => c.toLowerCase().contains(query));
              },
              onSelected: (v) => setState(() => _city = v),
            ),
            Text(
              _city == null ? 'No city chosen' : 'Chosen: $_city',
              style: caption,
            ),
          ]),
        ),
        GallerySection(
          'Select',
          child: column([
            NeoSelect<String>(
              label: 'Country',
              hint: 'Choose a country',
              helper: 'Opens below, or above near the bottom',
              value: _country,
              items: const [
                NeoSelectItem(value: 'ua', label: 'Ukraine'),
                NeoSelectItem(value: 'de', label: 'Germany'),
                NeoSelectItem(value: 'pl', label: 'Poland'),
                NeoSelectItem(value: 'us', label: 'United States'),
                NeoSelectItem(value: 'gb', label: 'United Kingdom'),
                NeoSelectItem(value: 'fr', label: 'France'),
                NeoSelectItem(value: 'es', label: 'Spain'),
                NeoSelectItem(value: 'it', label: 'Italy'),
                NeoSelectItem(value: 'nl', label: 'Netherlands'),
                NeoSelectItem(value: 'se', label: 'Sweden'),
              ],
              onChanged: (v) => setState(() => _country = v),
            ),
            NeoSelect<String>(
              label: 'Size',
              value: _size,
              items: const [
                NeoSelectItem(value: 's', label: 'Small'),
                NeoSelectItem(value: 'm', label: 'Medium'),
                NeoSelectItem(value: 'l', label: 'Large'),
                NeoSelectItem(
                  value: 'xl',
                  label: 'Extra large (sold out)',
                  enabled: false,
                ),
              ],
              onChanged: (v) => setState(() => _size = v),
            ),
            NeoSelect<String>(
              label: 'Plan',
              hint: 'Choose a plan',
              error: _plan == null ? 'Choose a plan to go on' : null,
              value: _plan,
              items: const [
                NeoSelectItem(
                  value: 'free',
                  label: 'Free',
                  icon: Icon(NeoIcons.person),
                ),
                NeoSelectItem(
                  value: 'team',
                  label: 'Team',
                  icon: Icon(NeoIcons.group),
                ),
              ],
              onChanged: (v) => setState(() => _plan = v),
            ),
            const NeoSelect<String>(
              label: 'Disabled',
              hint: 'Cannot be changed',
              value: null,
              items: [],
              onChanged: null,
            ),
          ]),
        ),
        GallerySection(
          'Masked',
          child: column([
            NeoTextField(
              label: 'Phone (Ukraine)',
              prefix: const Text('+38'),
              hint: _phoneMask.hint(),
              helper: _phone.isEmpty
                  ? 'Type or paste a number'
                  : 'Digits: ${_phoneMask.unmask(_phone)}',
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [_phoneMask],
              clearLabel: 'Clear phone',
              onChanged: (v) => setState(() => _phone = v),
            ),
            // German numbers vary in length (Berlin 30 12345678, Munich
            // 89 1234567, mobiles 151 23456789), so no mask: digits and
            // spaces, as in the hint.
            NeoTextField(
              label: 'Phone (Germany)',
              prefix: const Text('+49'),
              hint: '151 23456789',
              helper: 'Without the leading 0',
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9 ]')),
                LengthLimitingTextInputFormatter(16),
              ],
              clearLabel: 'Clear phone',
            ),
            NeoTextField(
              label: 'Date',
              hint: 'DD.MM.YYYY',
              keyboardType: TextInputType.number,
              inputFormatters: [_dateMask],
            ),
            NeoTextField(
              label: 'Card number',
              hint: _cardMask.hint('0'),
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.creditCardNumber],
              inputFormatters: [_cardMask],
              suffix: _cardMask.isComplete(_card)
                  ? const Icon(NeoIcons.check)
                  : null,
              onChanged: (v) => setState(() => _card = v),
            ),
          ]),
        ),
        GallerySection(
          'Time',
          child: column([
            NeoTimeField(
              label: 'Wake up',
              helper: 'Minutes in steps of 5',
              value: _wake,
              minuteStep: 5,
              onChanged: (v) => setState(() => _wake = v),
            ),
            NeoTimeField(
              label: 'Alarm, to the second',
              hint: 'Not set',
              helper: 'Opens in a dropdown',
              presentation: NeoPickerPresentation.dropdown,
              value: _alarm,
              units: const {
                NeoTimeUnit.hours,
                NeoTimeUnit.minutes,
                NeoTimeUnit.seconds,
              },
              onChanged: (v) => setState(() => _alarm = v),
            ),
            NeoDurationField(
              label: 'Timer',
              helper: 'Minutes and seconds, up to 90 minutes',
              value: _timer,
              units: const {NeoTimeUnit.minutes, NeoTimeUnit.seconds},
              max: const Duration(minutes: 90),
              onChanged: (v) => setState(() => _timer = v),
            ),
            NeoDurationField(
              label: 'Workout',
              helper: 'Hours and minutes',
              value: _workout,
              units: const {NeoTimeUnit.hours, NeoTimeUnit.minutes},
              minuteStep: 5,
              onChanged: (v) => setState(() => _workout = v),
            ),
            const NeoTimeField(
              label: 'Disabled',
              value: NeoTimeOfDay(hour: 12),
              onChanged: null,
            ),
          ]),
        ),
        GallerySection(
          'Date',
          child: column([
            NeoDateField(
              label: 'Deadline',
              helper: 'From today on, in a dropdown',
              presentation: NeoPickerPresentation.dropdown,
              value: _deadline,
              firstDate: _now,
              onChanged: (v) => setState(() => _deadline = v),
            ),
            NeoDateField(
              label: 'Birthday',
              hint: 'Not set',
              value: _birthday,
              lastDate: _now,
              onChanged: (v) => setState(() => _birthday = v),
            ),
            NeoCalendar(
              value: _day,
              onChanged: (v) => setState(() => _day = v),
            ),
          ]),
        ),
        GallerySection(
          'More',
          child: column([
            const NeoTextField(
              label: 'Bio',
              hint: 'A few words about you',
              maxLines: 5,
              minLines: 3,
              maxLength: 160,
            ),
            const NeoTextField(
              label: 'Disabled',
              hint: 'Cannot be changed',
              enabled: false,
            ),
            NeoTextField(
              label: 'Read only',
              readOnly: true,
              controller: _readOnly,
            ),
          ]),
        ),
      ],
    );
  }
}

const List<String> _cities = [
  'Amsterdam',
  'Athens',
  'Barcelona',
  'Berlin',
  'Brussels',
  'Bucharest',
  'Budapest',
  'Copenhagen',
  'Dublin',
  'Helsinki',
  'Kyiv',
  'Lisbon',
  'London',
  'Lviv',
  'Madrid',
  'Milan',
  'Munich',
  'Oslo',
  'Paris',
  'Prague',
  'Rome',
  'Stockholm',
  'Vienna',
  'Warsaw',
  'Zurich',
];

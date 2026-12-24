import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/navigator_app.dart';

class _Host extends StatefulWidget {
  const _Host({this.initial = 0, this.canContinue = true, this.log});

  final int initial;
  final bool canContinue;
  final List<String>? log;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int step = widget.initial;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 360,
      child: NeoWizard(
        currentStep: step,
        onStepChanged: (s) {
          widget.log?.add('go $s');
          setState(() => step = s);
        },
        onFinish: () => widget.log?.add('finish'),
        steps: [
          const NeoWizardStep(title: 'Account', content: Text('Step one')),
          NeoWizardStep(
            title: 'Address',
            content: const Text('Step two'),
            canContinue: widget.canContinue,
          ),
          const NeoWizardStep(title: 'Review', content: Text('Step three')),
        ],
      ),
    ),
  );
}

Finder _label(String text) =>
    find.textContaining(RegExp(text, caseSensitive: false), findRichText: true);

NeoButton _button(WidgetTester tester, String label) => tester.widget(
  find.ancestor(of: _label(label), matching: find.byType(NeoButton)),
);

void main() {
  testWidgets('next, back and finish', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(navigatorApp(_Host(log: log)));
    expect(find.text('Step one'), findsOneWidget);
    expect(_label('BACK'), findsNothing);
    await tester.tap(_label('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('Step two'), findsOneWidget);
    expect(find.text('Step one'), findsNothing);
    await tester.tap(_label('NEXT'));
    await tester.pumpAndSettle();
    expect(_label('FINISH'), findsOneWidget);
    await tester.tap(_label('FINISH'));
    await tester.tap(_label('BACK'));
    await tester.pumpAndSettle();
    expect(find.text('Step two'), findsOneWidget);
    expect(log, ['go 1', 'go 2', 'finish', 'go 1']);
  });

  testWidgets('a step that cannot continue keeps next off', (tester) async {
    await tester.pumpWidget(
      navigatorApp(const _Host(initial: 1, canContinue: false)),
    );
    expect(_button(tester, 'NEXT').onPressed, isNull);
    expect(_button(tester, 'BACK').onPressed, isNotNull);
  });

  testWidgets('no onFinish: the last button is off', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        NeoWizard(
          currentStep: 0,
          onStepChanged: (_) {},
          steps: const [NeoWizardStep(title: 'Only', content: Text('x'))],
        ),
      ),
    );
    expect(_button(tester, 'FINISH').onPressed, isNull);
  });

  testWidgets('a done marker goes back; the others are not buttons', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(navigatorApp(_Host(initial: 2, log: log)));
    final markers = find.descendant(
      of: find.byType(NeoStepIndicator),
      matching: find.byType(NeoInteraction),
    );
    expect(markers, findsNWidgets(2));
    await tester.tap(find.text('Account'), warnIfMissed: false);
    await tester.tap(markers.first);
    await tester.pumpAndSettle();
    expect(find.text('Step one'), findsOneWidget);
    expect(log, ['go 0']);
  });

  testWidgets('allowStepTaps false: no marker is a button', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        NeoWizard(
          currentStep: 1,
          allowStepTaps: false,
          onStepChanged: (_) {},
          steps: const [
            NeoWizardStep(title: 'A', content: Text('a')),
            NeoWizardStep(title: 'B', content: Text('b')),
          ],
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(NeoStepIndicator),
        matching: find.byType(NeoInteraction),
      ),
      findsNothing,
    );
  });

  testWidgets('the next button keeps the focus from step to step', (
    tester,
  ) async {
    await tester.pumpWidget(navigatorApp(const _Host()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Step two'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Step three'), findsOneWidget);
  });

  testWidgets('with less motion the steps switch at once', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _Host(),
        ),
      ),
    );
    await tester.tap(_label('NEXT'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Step one'), findsNothing);
  });

  testWidgets('right to left: the arrows turn', (tester) async {
    await tester.pumpWidget(
      navigatorApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: _Host(initial: 1),
        ),
      ),
    );
    final back = find.ancestor(
      of: _label('BACK'),
      matching: find.byType(NeoButton),
    );
    expect(
      find.descendant(of: back, matching: find.byIcon(NeoIcons.arrowForward)),
      findsOneWidget,
    );
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/components/button/neo_button.dart';
import 'package:neobrutalism/src/components/wizard/neo_step_indicator.dart';
import 'package:neobrutalism/src/foundation/neo_icons.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/wizard/neo_step_indicator_style.dart';

/// One step of a [NeoWizard].
@immutable
class NeoWizardStep {
  /// Creates a step.
  const NeoWizardStep({
    required this.title,
    required this.content,
    this.canContinue = true,
  });

  /// The step's name, under its marker.
  final String title;

  /// What the step asks for, shown while it is the current one.
  final Widget content;

  /// Whether the next button is on: false until the step is filled in.
  final bool canContinue;
}

/// A form in steps: a [NeoStepIndicator] at the top, the current step's
/// content, and the back and next buttons under it; on the last step the
/// next button finishes.
///
/// The wizard does not keep its step: [currentStep] is the one to show,
/// and the buttons call [onStepChanged] with the step to go to, as a
/// done step's marker does when [allowStepTaps] is true; the last step's
/// button calls [onFinish]. A step whose `canContinue` is false keeps the
/// next button off. The content fades from step to step, unless the
/// platform asks for less motion.
///
/// The wizard is a column as tall as its content; put it in a scroll view
/// if a step may be taller than the room.
class NeoWizard extends StatelessWidget {
  /// Creates a wizard.
  const NeoWizard({
    required this.steps,
    required this.currentStep,
    required this.onStepChanged,
    super.key,
    this.onFinish,
    this.allowStepTaps = true,
    this.backLabel = 'Back',
    this.nextLabel = 'Next',
    this.finishLabel = 'Finish',
    this.stateLabels = const NeoStepStateLabels(),
    this.style,
  }) : assert(steps.length > 0, 'a wizard needs a step'),
       assert(
         currentStep >= 0 && currentStep < steps.length,
         'currentStep must be one of the steps',
       );

  /// The steps, from the first.
  final List<NeoWizardStep> steps;

  /// The step shown.
  final int currentStep;

  /// Called with the step to go to.
  final ValueChanged<int> onStepChanged;

  /// Called by the last step's button; it is off when null.
  final VoidCallback? onFinish;

  /// Whether a done step's marker goes back to it.
  final bool allowStepTaps;

  /// The back button's text.
  final String backLabel;

  /// The next button's text.
  final String nextLabel;

  /// The last step's button's text.
  final String finishLabel;

  /// The words screen readers say about the steps.
  final NeoStepStateLabels stateLabels;

  /// Overrides the theme's step indicator style.
  final NeoStepIndicatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    final step = steps[currentStep];
    final last = currentStep == steps.length - 1;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : neo.motion.standard;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeoStepIndicator(
          titles: [for (final step in steps) step.title],
          currentStep: currentStep,
          onStepTapped: allowStepTaps ? onStepChanged : null,
          stateLabels: stateLabels,
          style: style,
        ),
        SizedBox(height: s.lg),
        AnimatedSwitcher(
          duration: duration,
          switchInCurve: neo.motion.curve,
          switchOutCurve: neo.motion.curve,
          layoutBuilder: (current, previous) =>
              Stack(children: [...previous, ?current]),
          child: KeyedSubtree(
            key: ValueKey<int>(currentStep),
            child: step.content,
          ),
        ),
        SizedBox(height: s.lg),
        Row(
          children: [
            if (currentStep > 0)
              NeoButton.secondary(
                label: backLabel,
                icon: Icon(rtl ? NeoIcons.arrowForward : NeoIcons.arrowBack),
                onPressed: () => onStepChanged(currentStep - 1),
              ),
            const Spacer(),
            NeoButton(
              // The same button from step to step, so that it keeps the
              // focus as the steps change.
              key: const ValueKey('next'),
              label: last ? finishLabel : nextLabel,
              trailingIcon: Icon(
                last
                    ? NeoIcons.check
                    : rtl
                    ? NeoIcons.arrowBack
                    : NeoIcons.arrowForward,
              ),
              onPressed: !step.canContinue
                  ? null
                  : last
                  ? onFinish
                  : () => onStepChanged(currentStep + 1),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('currentStep', currentStep));
  }
}

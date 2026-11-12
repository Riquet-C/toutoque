import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../common/providers/clock.dart';
import '../../../constants/app_sizes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_router.dart';
import '../application/dog_draft.dart';
import '../application/dogs_controller.dart';
import 'widgets/dog_form_steps.dart';

const _editableSteps = [
  DogFormStep.name,
  DogFormStep.birth,
  DogFormStep.weight,
  DogFormStep.lifestyle,
];

/// Creates a dog in short steps, or edits the active dog's profile. The
/// energy target is only asked at creation: afterwards it lives in the ration
/// settings.
class DogFormScreen extends HookConsumerWidget {
  const DogFormScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editedDog = isEditing ? ref.read(activeDogProvider) : null;
    final draft = useState(
      editedDog == null ? const DogDraft() : DogDraft.fromDog(editedDog),
    );
    final stepIndex = useState(0);
    final today = ref.watch(clockProvider)();
    final steps = isEditing ? _editableSteps : DogFormStep.values;
    final step = steps[stepIndex.value];
    final isLastStep = stepIndex.value == steps.length - 1;

    void goBack() {
      if (stepIndex.value > 0) {
        stepIndex.value--;
      } else {
        context.pop();
      }
    }

    Future<void> finish() async {
      await ref
          .read(dogsControllerProvider.notifier)
          .saveDraft(draft.value, today: today, editedDogId: editedDog?.id);
      if (!context.mounted) return;
      isEditing ? context.pop() : context.goNamed(AppRoute.start.name);
    }

    return PopScope(
      canPop: stepIndex.value == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) stepIndex.value--;
      },
      child: Scaffold(
        appBar: _StepAppBar(
          stepNumber: stepIndex.value + 1,
          stepCount: steps.length,
          canGoBack: stepIndex.value > 0 || context.canPop(),
          onBack: goBack,
        ),
        body: _StepBody(
          step: _CurrentStep(
            key: ValueKey(step),
            step: step,
            draft: draft.value,
            today: today,
            onChanged: (changed) => draft.value = changed,
          ),
          nextButton: _NextButton(
            label: _nextLabel(
              AppLocalizations.of(context)!,
              isLastStep: isLastStep,
              name: draft.value.name.trim(),
            ),
            onPressed: draft.value.isComplete(step, today)
                ? () => isLastStep ? finish() : stepIndex.value++
                : null,
          ),
        ),
      ),
    );
  }

  String _nextLabel(
    AppLocalizations l10n, {
    required bool isLastStep,
    required String name,
  }) {
    if (!isLastStep) return l10n.dogFormContinue;
    return isEditing ? l10n.save : l10n.dogFormCreate(name);
  }
}

class _StepAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StepAppBar({
    required this.stepNumber,
    required this.stepCount,
    required this.canGoBack,
    required this.onBack,
  });

  final int stepNumber;
  final int stepCount;
  final bool canGoBack;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: canGoBack ? BackButton(onPressed: onBack) : null,
      title: Text(
        AppLocalizations.of(context)!.dogFormStep(stepNumber, stepCount),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

/// The step scrolls, its button stays at the bottom.
class _StepBody extends StatelessWidget {
  const _StepBody({required this.step, required this.nextButton});

  final Widget step;
  final Widget nextButton;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: kDefaultPaddingAll,
              children: [step],
            ),
          ),
          nextButton,
        ],
      ),
    );
  }
}

class _CurrentStep extends StatelessWidget {
  const _CurrentStep({
    super.key,
    required this.step,
    required this.draft,
    required this.today,
    required this.onChanged,
  });

  final DogFormStep step;
  final DogDraft draft;
  final DateTime today;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) => switch (step) {
    DogFormStep.name => DogNameStep(draft: draft, onChanged: onChanged),
    DogFormStep.birth => DogBirthStep(
      draft: draft,
      today: today,
      onChanged: onChanged,
    ),
    DogFormStep.weight => DogWeightStep(draft: draft, onChanged: onChanged),
    DogFormStep.lifestyle => DogLifestyleStep(
      draft: draft,
      onChanged: onChanged,
    ),
    DogFormStep.target => DogTargetStep(
      draft: draft,
      today: today,
      onChanged: onChanged,
    ),
    DogFormStep.feeding => DogFeedingStep(
      draft: draft,
      today: today,
      onChanged: onChanged,
    ),
  };
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kDefaultPadding,
        Sizes.p8,
        kDefaultPadding,
        Sizes.p8,
      ),
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

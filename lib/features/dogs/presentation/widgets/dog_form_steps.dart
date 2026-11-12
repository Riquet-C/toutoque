import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../common/utils/keyboard.dart';
import '../../../../common/widgets/choice_list.dart';
import '../../../../common/widgets/number_field.dart';
import '../../../../common/widgets/segmented_pills.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../../ration/application/meals_per_day_provider.dart';
import '../../../ration/domain/energy_target.dart';
import '../../../ration/presentation/widgets/feeding_fields.dart';
import '../../application/dog_draft.dart';
import 'dog_labels.dart';

const _oldestDogAgeInYears = 30;
const _lowestBodyConditionScore = 1;
const _highestBodyConditionScore = 9;

typedef DraftChanged = ValueChanged<DogDraft>;

class DogNameStep extends StatelessWidget {
  const DogNameStep({super.key, required this.draft, required this.onChanged});

  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _StepColumn(
      title: l10n.dogNameTitle,
      children: [
        TextFormField(
          initialValue: draft.name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onTapOutside: dismissKeyboard,
          style: Theme.of(context).textTheme.displaySmall,
          decoration: InputDecoration(labelText: l10n.dogNameLabel),
          onChanged: (name) => onChanged(draft.copyWith(name: name)),
        ),
      ],
    );
  }
}

class DogBirthStep extends StatelessWidget {
  const DogBirthStep({
    super.key,
    required this.draft,
    required this.today,
    required this.onChanged,
  });

  final DogDraft draft;
  final DateTime today;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _StepColumn(
      title: l10n.dogBirthTitle(draft.name.trim()),
      children: [
        _BirthDateTile(
          birthDate: draft.birthDate,
          today: today,
          onPicked: (date) => onChanged(draft.copyWith(birthDate: date)),
        ),
        _Hint(l10n.dogBirthDateHint),
        gapH16,
        _Label(l10n.dogSterilisedLabel),
        _YesNoPills(
          selected: draft.isSterilised,
          onSelected: (value) => onChanged(draft.copyWith(isSterilised: value)),
        ),
      ],
    );
  }
}

class DogWeightStep extends StatelessWidget {
  const DogWeightStep({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _StepColumn(
      title: l10n.dogWeightTitle(draft.name.trim()),
      children: [
        NumberField(
          label: l10n.dogCurrentWeightLabel,
          unit: l10n.kgUnit,
          allowsDecimal: true,
          initialValue: draft.currentWeightKg,
          onChanged: (kg) =>
              onChanged(draft.copyWith(currentWeightKg: () => kg)),
        ),
        gapH24,
        _Label(l10n.dogIdealWeightTitle),
        SegmentedPills<IdealWeightSource>(
          segments: [
            PillSegment(
              value: IdealWeightSource.known,
              label: l10n.dogIdealWeightKnown,
            ),
            PillSegment(
              value: IdealWeightSource.bodyCondition,
              label: l10n.dogIdealWeightFromCondition,
            ),
          ],
          selected: draft.idealWeightSource,
          onSelected: (source) =>
              onChanged(draft.copyWith(idealWeightSource: source)),
        ),
        gapH16,
        switch (draft.idealWeightSource) {
          IdealWeightSource.known => _KnownIdealWeight(
            draft: draft,
            onChanged: onChanged,
          ),
          IdealWeightSource.bodyCondition => _BodyConditionScore(
            draft: draft,
            onChanged: onChanged,
          ),
        },
      ],
    );
  }
}

class DogLifestyleStep extends StatelessWidget {
  const DogLifestyleStep({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _StepColumn(
      title: l10n.dogLifestyleTitle(draft.name.trim()),
      children: [
        _Label(l10n.dogActivityLabel),
        ChoiceList<ActivityLevel>(
          choices: [
            for (final level in ActivityLevel.values)
              Choice(
                value: level,
                label: level.label(l10n),
                hint: level.hint(l10n),
              ),
          ],
          selected: draft.activityLevel,
          onSelected: (level) =>
              onChanged(draft.copyWith(activityLevel: level)),
        ),
        gapH24,
        _Label(l10n.dogBreedLabel),
        ChoiceList<BreedGroup>(
          choices: [
            for (final group in BreedGroup.values)
              Choice(value: group, label: group.label(l10n)),
          ],
          selected: draft.breedGroup,
          onSelected: (group) => onChanged(draft.copyWith(breedGroup: group)),
        ),
        gapH24,
        _Label(l10n.dogVetConditionLabel),
        _YesNoPills(
          selected: draft.hasVetFollowedCondition,
          onSelected: (value) =>
              onChanged(draft.copyWith(hasVetFollowedCondition: value)),
        ),
        _Hint(l10n.dogVetConditionHint),
      ],
    );
  }
}

class DogTargetStep extends StatelessWidget {
  const DogTargetStep({
    super.key,
    required this.draft,
    required this.today,
    required this.onChanged,
  });

  final DogDraft draft;
  final DateTime today;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final methods = draft.availableMethods(today);
    final target = draft.energyTarget(today);

    return _StepColumn(
      title: l10n.dogTargetTitle(draft.name.trim()),
      children: [
        if (methods.length == 1)
          _Hint(l10n.dogTargetVetOnly)
        else
          ChoiceList<EnergyMethod>(
            choices: [
              for (final method in methods)
                Choice(
                  value: method,
                  label: method.label(l10n),
                  hint: method.hint(l10n),
                ),
            ],
            selected: draft.chosenMethod(today),
            onSelected: (method) =>
                onChanged(draft.copyWith(energyMethod: method)),
          ),
        gapH16,
        _MethodFields(
          method: draft.chosenMethod(today),
          draft: draft,
          onChanged: onChanged,
        ),
        if (target != null) ...[
          gapH24,
          _TargetSummary(
            dailyKcal: target.dailyKcal,
            fediafRange: draft.profile.isPuppy(today)
                ? null
                : draft.profile.fediafRange(today),
          ),
        ],
      ],
    );
  }
}

class DogFeedingStep extends StatelessWidget {
  const DogFeedingStep({
    super.key,
    required this.draft,
    required this.today,
    required this.onChanged,
  });

  final DogDraft draft;
  final DateTime today;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _StepColumn(
      title: l10n.dogFeedingTitle(draft.name.trim()),
      children: [
        FeedingFields(
          feeding: draft.feeding,
          targetKcal: draft.energyTarget(today)?.dailyKcal,
          onChanged: (feeding) => onChanged(draft.copyWith(feeding: feeding)),
        ),
        gapH24,
        _Label(l10n.settingsMealsPerDay),
        SegmentedPills<int>(
          segments: [
            for (final count in mealsPerDayChoices)
              PillSegment(value: count, label: '$count'),
          ],
          selected: draft.mealsPerDay,
          onSelected: (count) => onChanged(draft.copyWith(mealsPerDay: count)),
        ),
      ],
    );
  }
}

class _StepColumn extends StatelessWidget {
  const _StepColumn({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        gapH24,
        ...children,
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Sizes.p8),
      child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Sizes.p8),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _YesNoPills extends StatelessWidget {
  const _YesNoPills({required this.selected, required this.onSelected});

  final bool? selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SegmentedPills<bool?>(
      segments: [
        PillSegment(value: true, label: l10n.yes),
        PillSegment(value: false, label: l10n.no),
      ],
      selected: selected,
      onSelected: (value) => onSelected(value!),
    );
  }
}

class _BirthDateTile extends StatelessWidget {
  const _BirthDateTile({
    required this.birthDate,
    required this.today,
    required this.onPicked,
  });

  final DateTime? birthDate;
  final DateTime today;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final birthDate = this.birthDate;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.p20),
      side: BorderSide(color: context.palette.onGroundTertiary),
    );

    return Material(
      color: context.palette.raised,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: () => _pick(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sizes.p20,
            vertical: Sizes.p16,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.dogBirthDateLabel, style: textTheme.bodyLarge),
              ),
              Text(
                birthDate == null
                    ? l10n.dogBirthDatePick
                    : DateFormat('d MMMM y', 'fr_FR').format(birthDate),
                style: textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ?? today,
      firstDate: DateTime(today.year - _oldestDogAgeInYears),
      lastDate: today,
    );
    if (picked != null) onPicked(picked);
  }
}

class _KnownIdealWeight extends StatelessWidget {
  const _KnownIdealWeight({required this.draft, required this.onChanged});

  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          label: l10n.dogIdealWeightLabel,
          unit: l10n.kgUnit,
          allowsDecimal: true,
          autofocus: false,
          initialValue: draft.knownIdealWeightKg,
          onChanged: (kg) =>
              onChanged(draft.copyWith(knownIdealWeightKg: () => kg)),
        ),
        _Hint(l10n.dogIdealWeightHint),
      ],
    );
  }
}

class _BodyConditionScore extends StatelessWidget {
  const _BodyConditionScore({required this.draft, required this.onChanged});

  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final score = draft.bodyConditionScore;
    final idealWeightKg = draft.idealWeightKg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.dogConditionScoreTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        gapH8,
        SegmentedPills<int?>(
          segments: [
            for (
              var value = _lowestBodyConditionScore;
              value <= _highestBodyConditionScore;
              value++
            )
              PillSegment(value: value, label: '$value'),
          ],
          selected: score,
          onSelected: (value) =>
              onChanged(draft.copyWith(bodyConditionScore: value)),
        ),
        if (score != null) _Hint(bodyConditionDescription(l10n, score)),
        if (idealWeightKg != null) ...[
          gapH12,
          Text(
            l10n.dogConditionScoreResult(
              l10n.kgWithUnit(formatKilograms(idealWeightKg)),
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ],
    );
  }
}

class _MethodFields extends StatelessWidget {
  const _MethodFields({
    required this.method,
    required this.draft,
    required this.onChanged,
  });

  final EnergyMethod? method;
  final DogDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return switch (method) {
      null || EnergyMethod.estimate => const SizedBox.shrink(),
      EnergyMethod.vetFigure => NumberField(
        label: l10n.dogVetKcalLabel,
        unit: l10n.kcalUnit,
        autofocus: false,
        initialValue: draft.vetKcal,
        onChanged: (kcal) => onChanged(draft.copyWith(vetKcal: () => kcal)),
      ),
      EnergyMethod.stableIntake => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.p12,
        children: [
          NumberField(
            label: l10n.dogStableGramsLabel,
            unit: l10n.gramsUnit,
            autofocus: false,
            initialValue: draft.stableIntakeGrams,
            onChanged: (grams) =>
                onChanged(draft.copyWith(stableIntakeGrams: () => grams)),
          ),
          NumberField(
            label: l10n.dogStableKcalLabel,
            unit: l10n.kcalUnit,
            autofocus: false,
            initialValue: draft.stableIntakeKcalPer100g,
            onChanged: (kcal) =>
                onChanged(draft.copyWith(stableIntakeKcalPer100g: () => kcal)),
          ),
        ],
      ),
    };
  }
}

class _TargetSummary extends StatelessWidget {
  const _TargetSummary({required this.dailyKcal, required this.fediafRange});

  final double dailyKcal;

  /// Absent for a puppy, which FEDIAF's adult table does not cover.
  final FediafRange? fediafRange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final fediafRange = this.fediafRange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.p24,
        vertical: Sizes.p20,
      ),
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(Sizes.p24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.kcalWithUnit(formatGrams(dailyKcal)),
            style: textTheme.displayMedium,
          ),
          Text(l10n.dogTargetPerDay, style: textTheme.bodyMedium),
          if (fediafRange != null) ...[
            gapH12,
            Text(
              l10n.dogFediafRange(
                l10n.kcalWithUnit(formatGrams(fediafRange.lowKcal)),
                l10n.kcalWithUnit(formatGrams(fediafRange.highKcal)),
              ),
              style: textTheme.bodySmall,
            ),
            if (!fediafRange.contains(dailyKcal))
              Text(
                l10n.dogFediafOutside,
                style: textTheme.bodySmall!.copyWith(
                  color: context.palette.onGround,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

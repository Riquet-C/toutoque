import 'package:flutter/material.dart';

import '../../../../common/utils/keyboard.dart';
import '../../../../common/widgets/choice_list.dart';
import '../../../../common/widgets/number_field.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/feeding_draft.dart';
import '../../domain/feeding_setup.dart';

extension FeedingStyleLabels on FeedingStyle {
  String label(AppLocalizations l10n) => switch (this) {
    FeedingStyle.kibbleOnly => l10n.feedingKibbleOnly,
    FeedingStyle.homemade => l10n.feedingHomemade,
    FeedingStyle.homemadeWithKibble => l10n.feedingHomemadeWithKibble,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    FeedingStyle.kibbleOnly => l10n.feedingKibbleOnlyHint,
    FeedingStyle.homemade => l10n.feedingHomemadeHint,
    FeedingStyle.homemadeWithKibble => l10n.feedingHomemadeWithKibbleHint,
  };
}

/// The kind of ration, then the kibble it uses, if any.
class FeedingFields extends StatelessWidget {
  const FeedingFields({
    super.key,
    required this.feeding,
    required this.targetKcal,
    required this.onChanged,
  });

  final FeedingDraft feeding;

  /// What a homemade ration shares with the kibble next to it.
  final double? targetKcal;
  final ValueChanged<FeedingDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = feeding.style;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceList<FeedingStyle>(
          choices: [
            for (final style in FeedingStyle.values)
              Choice(
                value: style,
                label: style.label(l10n),
                hint: style.hint(l10n),
              ),
          ],
          selected: style,
          onSelected: (style) => onChanged(feeding.copyWith(style: style)),
        ),
        if (style != null && style.usesKibble) ...[
          gapH24,
          _KibbleFields(
            feeding: feeding,
            targetKcal: targetKcal,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}

class _KibbleFields extends StatelessWidget {
  const _KibbleFields({
    required this.feeding,
    required this.targetKcal,
    required this.onChanged,
  });

  final FeedingDraft feeding;
  final double? targetKcal;
  final ValueChanged<FeedingDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.p12,
      children: [
        TextFormField(
          initialValue: feeding.kibbleName,
          textCapitalization: TextCapitalization.sentences,
          onTapOutside: dismissKeyboard,
          decoration: InputDecoration(labelText: l10n.dogKibbleNameLabel),
          onChanged: (name) => onChanged(feeding.copyWith(kibbleName: name)),
        ),
        NumberField(
          label: l10n.dogKibbleKcalLabel,
          unit: l10n.kcalUnit,
          autofocus: false,
          initialValue: feeding.kibbleKcalPer100g,
          onChanged: (kcal) =>
              onChanged(feeding.copyWith(kibbleKcalPer100g: () => kcal)),
        ),
        if (feeding.isMixed)
          NumberField(
            label: l10n.dogKibbleGramsLabel,
            unit: l10n.gramsUnit,
            autofocus: false,
            initialValue: feeding.kibbleGramsPerDay,
            errorText: feeding.leavesRoomForHomemade(targetKcal)
                ? null
                : l10n.dogKibbleTooMuch,
            onChanged: (grams) =>
                onChanged(feeding.copyWith(kibbleGramsPerDay: () => grams)),
          ),
      ],
    );
  }
}

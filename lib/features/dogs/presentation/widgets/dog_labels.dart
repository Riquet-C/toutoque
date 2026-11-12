import '../../../../l10n/app_localizations.dart';
import '../../../ration/domain/energy_target.dart';
import '../../application/dog_draft.dart';

extension ActivityLevelLabels on ActivityLevel {
  String label(AppLocalizations l10n) => switch (this) {
    ActivityLevel.lethargic => l10n.activityLethargic,
    ActivityLevel.sedentaryUnderOneHour => l10n.activitySedentary,
    ActivityLevel.calmOneToTwoHours => l10n.activityCalm,
    ActivityLevel.normalThreeHours => l10n.activityNormal,
    ActivityLevel.activeOverThreeHours => l10n.activityActive,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    ActivityLevel.lethargic => l10n.activityLethargicHint,
    ActivityLevel.sedentaryUnderOneHour => l10n.activitySedentaryHint,
    ActivityLevel.calmOneToTwoHours => l10n.activityCalmHint,
    ActivityLevel.normalThreeHours => l10n.activityNormalHint,
    ActivityLevel.activeOverThreeHours => l10n.activityActiveHint,
  };
}

extension BreedGroupLabels on BreedGroup {
  String label(AppLocalizations l10n) => switch (this) {
    BreedGroup.nordicRetrieverOrNewfoundland => l10n.breedNordic,
    BreedGroup.beagleOrCocker => l10n.breedBeagle,
    BreedGroup.sighthoundOrDogoArgentino => l10n.breedSighthound,
    BreedGroup.other => l10n.breedOther,
  };
}

extension EnergyMethodLabels on EnergyMethod {
  String label(AppLocalizations l10n) => switch (this) {
    EnergyMethod.estimate => l10n.energyMethodEstimate,
    EnergyMethod.stableIntake => l10n.energyMethodStableIntake,
    EnergyMethod.vetFigure => l10n.energyMethodVetFigure,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    EnergyMethod.estimate => l10n.energyMethodEstimateHint,
    EnergyMethod.stableIntake => l10n.energyMethodStableIntakeHint,
    EnergyMethod.vetFigure => l10n.energyMethodVetFigureHint,
  };
}

/// WSAVA groups: below, at and above the ideal of 4 to 5 out of 9.
const _highestThinScore = 3;
const _highestIdealScore = 5;

String bodyConditionDescription(AppLocalizations l10n, int score) {
  if (score <= _highestThinScore) return l10n.dogConditionScoreThin;
  if (score <= _highestIdealScore) return l10n.dogConditionScoreIdeal;
  return l10n.dogConditionScoreHeavy;
}

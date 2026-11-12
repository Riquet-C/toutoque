import 'package:dog_ration/features/ration/application/feeding_draft.dart';
import 'package:dog_ration/features/ration/domain/feeding_setup.dart';
import 'package:flutter_test/flutter_test.dart';

const _target = 1000.0;

void main() {
  test('a homemade ration needs nothing more', () {
    const draft = FeedingDraft(style: FeedingStyle.homemade);

    expect(draft.isComplete(_target), isTrue);
    expect(draft.setup.kibble, isNull);
    expect(draft.mixedKibbleGramsPerDay, 0);
  });

  test('kibble alone needs its name and energy, not its grams', () {
    const draft = FeedingDraft(style: FeedingStyle.kibbleOnly);

    expect(draft.isComplete(_target), isFalse);
    expect(
      draft
          .copyWith(kibbleName: 'Adulte', kibbleKcalPer100g: () => 380)
          .isComplete(_target),
      isTrue,
    );
  });

  test('kibble next to a homemade ration must leave it some energy', () {
    const draft = FeedingDraft(
      style: FeedingStyle.homemadeWithKibble,
      kibbleName: 'Adulte',
      kibbleKcalPer100g: 400,
    );

    expect(
      draft.copyWith(kibbleGramsPerDay: () => 200).isComplete(_target),
      isTrue,
    );
    expect(
      draft.copyWith(kibbleGramsPerDay: () => 250).isComplete(_target),
      isFalse,
    );
  });

  test('starts from the current setup and its kibble grams', () {
    final draft = FeedingDraft.fromSetup(
      FeedingSetup(
        style: FeedingStyle.homemadeWithKibble,
        kibble: kibbleFood(name: "Hill's i/d", kcalPer100g: 360),
      ),
      kibbleGramsPerDay: 120,
    );

    expect(draft.kibbleName, "Hill's i/d");
    expect(draft.kibbleKcalPer100g, 360);
    expect(draft.kibbleGramsPerDay, 120);
  });
}

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dogs/application/dogs_controller.dart';
import '../data/feeding_repository.dart';
import '../data/feeding_setup_repository.dart';
import '../domain/feeding_setup.dart';
import 'feeding_draft.dart';
import 'ration_settings_controller.dart';

part 'feeding_setup_controller.g.dart';

/// How the active dog is fed. Null without an active dog.
@Riverpod(keepAlive: true)
class FeedingSetupController extends _$FeedingSetupController {
  @override
  FeedingSetup? build() {
    final dogId = ref.watch(activeDogIdProvider);
    if (dogId == null) return null;

    final stored = ref.watch(feedingSetupRepositoryProvider).load(dogId);
    if (stored == null) {
      return ref.watch(feedingRepositoryProvider).defaultFeedingSetupFor(dogId);
    }
    return _withKnownKibble(stored);
  }

  /// The stored kibble keeps only a name and an energy: a kibble the app
  /// already knows gets its price and bag back.
  FeedingSetup _withKnownKibble(FeedingSetup setup) {
    final kibble = setup.kibble;
    if (kibble == null) return setup;
    return FeedingSetup(
      style: setup.style,
      kibble: ref.read(feedingRepositoryProvider).withKnownDetails(kibble),
    );
  }

  /// A dog can move from kibble to a homemade ration and back: the kibble
  /// grams follow, since only a mixed ration weighs them.
  Future<void> save(FeedingDraft draft) async {
    final setup = draft.setup;
    state = _withKnownKibble(setup);
    await ref
        .read(feedingSetupRepositoryProvider)
        .save(ref.read(activeDogIdProvider)!, setup);
    final settings = ref.read(rationSettingsControllerProvider);
    await ref
        .read(rationSettingsControllerProvider.notifier)
        .save(
          settings.copyWith(kibbleGramsPerDay: draft.mixedKibbleGramsPerDay),
        );
  }
}

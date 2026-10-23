import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'served_meals_provider.g.dart';

/// Indexes of today's meals already served. Kept in memory only: it starts
/// over when the app restarts.
@Riverpod(keepAlive: true)
class ServedMeals extends _$ServedMeals {
  @override
  Set<int> build() => const {};

  void serve(int mealIndex) {
    state = {...state, mealIndex};
  }
}

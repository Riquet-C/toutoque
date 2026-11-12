import 'package:dog_ration/features/ration/presentation/shopping_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

const _scrollStep = 200.0;

Future<void> _scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      _scrollStep,
      scrollable: find.byType(Scrollable).first,
    );

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  testWidgets('an empty pantry lists what to buy for 14 days', (tester) async {
    await pumpWidget(tester, child: const ShoppingScreen());

    expect(find.text('Plus de boîte prête'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    await _scrollTo(tester, find.text('4,4 kg'));
    await _scrollTo(tester, find.text('3 paquets de 1 kg'));
    await _scrollTo(tester, find.text('1 sac de 12 kg'));
    expect(find.text('Encore en stock'), findsNothing);
  });

  testWidgets('recording a purchase moves the food to the stock', (
    tester,
  ) async {
    await pumpWidget(tester, child: const ShoppingScreen());

    await _scrollTo(tester, find.text('3 paquets de 1 kg'));
    await tester.tap(find.text('3 paquets de 1 kg'));
    await tester.pumpAndSettle();
    expect(find.text('paquets de 1 kg'), findsOneWidget);

    await tester.tap(find.text('Ajouter au stock'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Encore en stock'));
    await _scrollTo(tester, find.text('Encore 17 jours'));
  });
}

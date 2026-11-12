import 'package:dog_ration/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

const _scrollStep = 200.0;

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  testWidgets('shows the current settings', (tester) async {
    await pumpWidget(tester, child: const SettingsScreen());

    expect(find.text('1 498 kcal'), findsOneWidget);
    expect(find.text('120 g'), findsOneWidget);
    expect(find.text('7,0 g'), findsOneWidget);
    expect(find.text('Prescrit : 24 g'), findsOneWidget);
  });

  testWidgets('editing the target saves it', (tester) async {
    await pumpWidget(tester, child: const SettingsScreen());

    await tester.tap(find.text('1 498 kcal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1600');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('1 600 kcal'), findsOneWidget);
  });

  testWidgets('refuses a target below the kibble energy', (tester) async {
    await pumpWidget(tester, child: const SettingsScreen());

    await tester.tap(find.text('1 498 kcal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '400');
    await tester.pump();

    expect(
      find.text("L'objectif doit dépasser l'énergie des croquettes, 432 kcal."),
      findsOneWidget,
    );
  });

  testWidgets('opens the recipe', (tester) async {
    await pumpWidget(tester, child: const SettingsScreen());

    await tester.scrollUntilVisible(
      find.text('Voir ma recette'),
      _scrollStep,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Voir ma recette'));
    await tester.pumpAndSettle();

    expect(find.text('Ma recette'), findsOneWidget);
    expect(find.text('Tu en mets 7,0 g'), findsOneWidget);
  });

  testWidgets('switching to a homemade ration drops the kibble row', (
    tester,
  ) async {
    await pumpWidget(tester, child: const SettingsScreen());
    expect(find.text('Croquettes par jour'), findsOneWidget);

    await tester.tap(find.text('Type de ration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Une ration maison'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Croquettes par jour'), findsNothing);
    expect(find.textContaining('Une ration maison'), findsOneWidget);
  });
}

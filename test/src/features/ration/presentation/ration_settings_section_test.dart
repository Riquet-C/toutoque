import 'package:dog_ration/features/ration/presentation/widgets/ration_settings_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

Widget _scrollable(Widget child) => SingleChildScrollView(child: child);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
  });

  testWidgets('shows the current settings', (tester) async {
    await pumpWidget(tester, child: _scrollable(const RationSettingsSection()));

    expect(find.text('1 498 kcal'), findsOneWidget);
    expect(find.text('120 g'), findsOneWidget);
    expect(find.text('7,0 g'), findsOneWidget);
    expect(find.text('Prescrit : 24 g'), findsOneWidget);
  });

  testWidgets('editing the target saves it', (tester) async {
    await pumpWidget(tester, child: _scrollable(const RationSettingsSection()));

    await tester.tap(find.text('1 498 kcal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1600');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('1 600 kcal'), findsOneWidget);
  });

  testWidgets('refuses a target below the kibble energy', (tester) async {
    await pumpWidget(tester, child: _scrollable(const RationSettingsSection()));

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
    await pumpWidget(tester, child: _scrollable(const RationSettingsSection()));

    await tester.tap(find.text('Voir ma recette'));
    await tester.pumpAndSettle();

    expect(find.text('Ma recette'), findsOneWidget);
    expect(find.text('Tu en mets 7,0 g'), findsOneWidget);
  });
}

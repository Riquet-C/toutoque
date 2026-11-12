import 'package:dog_ration/features/ration/application/pantry_controller.dart';
import 'package:dog_ration/features/ration/presentation/batch_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

const _scrollStep = 200.0;

/// Longer than the four seconds a toast stays on screen.
const _toastLifetime = Duration(seconds: 6);

Finder _richText(String text) => find.text(text, findRichText: true);

Future<void> _letToastClose(WidgetTester tester) async {
  await tester.pump(_toastLifetime);
  await tester.pumpAndSettle();
}

int _freezerBoxes(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(BatchScreen)),
).read(pantryControllerProvider).freezerBoxes;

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

  testWidgets('asks for the meat bought before anything else', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    expect(
      find.textContaining('Indique le poids de viande achetée'),
      findsOneWidget,
    );
  });

  testWidgets('turns 4 kg of turkey into 12 days to cook', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();

    expect(find.text('12'), findsOneWidget);
    expect(find.textContaining('Il restera 258 g de dinde.'), findsOneWidget);
    await _scrollTo(tester, _richText('3 742 g'));
    expect(find.text('Pesé cru, 2 807 g après cuisson'), findsOneWidget);
  });

  testWidgets('shows what goes in each daily box', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();
    await _scrollTo(tester, find.text('Par boîte'));
    await tester.tap(find.text('Par boîte'));
    await tester.pump();

    await _scrollTo(tester, _richText('778 g'));
    expect(find.text('Dans chacune des 12 boîtes'), findsOneWidget);
    await _scrollTo(tester, _richText('471 g'));
  });

  testWidgets('says when the meat does not cover one day', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.enterText(find.byType(TextField), '200');
    await tester.pump();

    expect(
      find.text(
        'Pas assez pour un jour : il faut 312 g de dinde par jour, poids cru.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('switching to chicken recomputes the batch', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.tap(find.text('Poulet'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();

    expect(find.text('13'), findsOneWidget);
    expect(find.textContaining('Il restera 130 g de poulet.'), findsOneWidget);
  });

  testWidgets('tapping outside the field closes the keyboard', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Préparer un lot'));
    await tester.pump();

    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('a prepared batch is recorded only once', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();
    await _scrollTo(tester, find.text("J'ai préparé ce lot"));
    await tester.tap(find.text("J'ai préparé ce lot"));
    await tester.pump();

    expect(_freezerBoxes(tester), 12);
    expect(find.text('12 boîtes ajoutées au congélateur'), findsOneWidget);
    expect(find.text("J'ai préparé ce lot"), findsNothing);
    await tester.tap(find.text('Lot noté'));
    await tester.pump();
    expect(_freezerBoxes(tester), 12);
    await _letToastClose(tester);
  });

  testWidgets('a new weight allows recording another batch', (tester) async {
    await pumpWidget(tester, child: const BatchScreen());

    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();
    await _scrollTo(tester, find.text("J'ai préparé ce lot"));
    await tester.tap(find.text("J'ai préparé ce lot"));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '2000');
    await tester.pump();

    await _scrollTo(tester, find.text("J'ai préparé ce lot"));
    await _letToastClose(tester);
  });
}

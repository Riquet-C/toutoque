import 'package:dog_ration/features/ration/presentation/batch_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

const _scrollStep = 200.0;

Finder _richText(String text) => find.text(text, findRichText: true);

Future<void> _scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      _scrollStep,
      scrollable: find.byType(Scrollable).first,
    );

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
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
}

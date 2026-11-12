import 'package:dog_ration/common/providers/clock.dart';
import 'package:dog_ration/common/providers/shared_preferences.dart';
import 'package:dog_ration/features/dogs/application/dogs_controller.dart';
import 'package:dog_ration/l10n/app_localizations.dart';
import 'package:dog_ration/routing/app_router.dart';
import 'package:dog_ration/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../utils/test_helper.dart';

const _scrollStep = 200.0;
final _today = DateTime(2026, 10, 27);

Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
  await waitForAppReady();
  final container = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(() => _today)],
  );
  addTearDown(container.dispose);
  await container.read(sharedPreferencesProvider.future);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        theme: MyTheme.light,
        routerConfig: container.read(goRouterProvider),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    _scrollStep,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _continue(WidgetTester tester) async {
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
  });

  testWidgets('a fresh install creates its first dog, a puppy', (tester) async {
    final container = await _pumpApp(tester);
    expect(find.text("Comment s'appelle ton chien ?"), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'Rex');
    await tester.pump();
    await _continue(tester);

    await tester.tap(find.text('Choisir une date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oui'));
    await tester.pump();
    await _continue(tester);

    await tester.enterText(find.byType(TextFormField).at(0), '12,5');
    await tester.enterText(find.byType(TextFormField).at(1), '14');
    await tester.pump();
    await _continue(tester);

    await _tapVisible(tester, find.text('Normal'));
    await _tapVisible(tester, find.text('Autre race ou croisé'));
    await _tapVisible(tester, find.text('Non'));
    await _continue(tester);

    expect(find.textContaining('seule ta véto peut fixer'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '900');
    await tester.pump();
    expect(find.text('900\u00A0kcal'), findsOneWidget);
    await _continue(tester);

    await tester.tap(find.text('Des croquettes seules'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Croquettes chiot',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '360');
    await tester.pump();
    await _tapVisible(tester, find.text('Ajouter Rex'));

    expect(find.text('Matin pour Rex'), findsOneWidget);
    expect(find.text('Croquettes chiot'), findsOneWidget);
    final rex = container.read(activeDogProvider)!;
    expect(rex.currentWeightKg, 12.5);
    expect(rex.idealWeightKg, 14);
    expect(rex.isPuppy(_today), isTrue);
  });
}

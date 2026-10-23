import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dog_ration/l10n/app_localizations.dart';
import 'package:dog_ration/routing/app_router.dart';
import 'package:dog_ration/utils/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:toastification/toastification.dart';

import 'src/mock.dart';
import 'utils/test_helper.dart';

Future<void> pumpWidget(
  WidgetTester tester, {
  required Widget child,
  MockGoRouter? goRouter,
  List<Override> extraOverrides = const [],
}) async {
  await waitForAppReady();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (goRouter != null) goRouterProvider.overrideWithValue(goRouter),
        ...extraOverrides,
      ],
      child: ToastificationWrapper(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          theme: MyTheme.light,
          darkTheme: MyTheme.dark,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> pumpWithRouter(
  WidgetTester tester, {
  required GoRouter router,
  List<Override> extraOverrides = const [],
}) async {
  await waitForAppReady();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        goRouterProvider.overrideWithValue(router),
        ...extraOverrides,
      ],
      child: ToastificationWrapper(
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          theme: MyTheme.light,
          darkTheme: MyTheme.dark,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

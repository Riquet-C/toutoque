import 'package:flutter/material.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:toastification/toastification.dart';

import 'common/application/app_in_background_provider.dart';
import 'common/application/theme_mode_provider.dart';
import 'common/providers/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';
import 'utils/theme.dart';

/// Waits for shared preferences, which back the theme mode, before showing the app.
class ReadyAppOrBlankApp extends HookConsumerWidget {
  final Widget ready;

  const ReadyAppOrBlankApp(this.ready, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSharedPreferencesReady =
        ref.watch(sharedPreferencesProvider).value != null;

    if (isSharedPreferencesReady) {
      return MyAppWrappers(child: ready);
    }

    return const MaterialApp();
  }
}

class MyAppWrappers extends HookConsumerWidget {
  final Widget child;

  const MyAppWrappers({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FGBGNotifier(
      onEvent: (event) {
        try {
          ref.read(appInBackgroundProvider.notifier).set(event);
        } catch (e) {
          Sentry.captureException(e);
        }
      },
      child: ToastificationWrapper(child: child),
    );
  }
}

class MyApp extends HookConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: ReadyAppOrBlankApp(
        MaterialApp.router(
          routerConfig: goRouter,
          debugShowCheckedModeBanner: false,
          restorationScopeId: 'app',
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
          locale: const Locale('fr'),
          theme: MyTheme.light,
          darkTheme: MyTheme.dark,
          themeMode: themeMode,
        ),
      ),
    );
  }
}

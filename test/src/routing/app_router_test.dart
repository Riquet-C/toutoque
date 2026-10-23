import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dog_ration/routing/not_found_screen.dart';
import 'package:dog_ration/utils/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../utils/test_helper.dart';

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
    await waitForAppReady();
  });

  testWidgets('unknown route shows 404', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: MyTheme.light,
          routerConfig: GoRouter(
            initialLocation: '/unknown-route',
            routes: [
              GoRoute(path: '/', builder: (_, _) => const Placeholder()),
            ],
            errorBuilder: (_, _) => const NotFoundScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('404 - Page not found!'), findsOneWidget);
  });
}

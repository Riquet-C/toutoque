import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/widgets/my_tabs_screen.dart';
import 'not_found_screen.dart';

part 'app_router.g.dart';

final navigatorKey = GlobalKey<NavigatorState>();

enum AppRoute { start, notFound }

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    navigatorKey: navigatorKey,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      FlutterNativeSplash.remove();
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: AppRoute.start.name,
        builder: (context, state) => const MyTabsScreen(),
      ),
      GoRoute(
        path: '/notFound',
        name: AppRoute.notFound.name,
        builder: (context, state) => const NotFoundScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
}

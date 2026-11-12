import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/widgets/my_tabs_screen.dart';
import '../features/dogs/application/dogs_controller.dart';
import '../features/dogs/presentation/dog_form_screen.dart';
import 'not_found_screen.dart';

part 'app_router.g.dart';

final navigatorKey = GlobalKey<NavigatorState>();

enum AppRoute { start, dogCreation, dogEdit, notFound }

const _dogCreationPath = '/chien/nouveau';

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    navigatorKey: navigatorKey,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      FlutterNativeSplash.remove();
      final hasNoDog = ref.read(dogsControllerProvider).all.isEmpty;
      final isCreatingADog = state.matchedLocation == _dogCreationPath;
      return hasNoDog && !isCreatingADog ? _dogCreationPath : null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: AppRoute.start.name,
        builder: (context, state) => const MyTabsScreen(),
      ),
      GoRoute(
        path: _dogCreationPath,
        name: AppRoute.dogCreation.name,
        builder: (context, state) => const DogFormScreen(),
      ),
      GoRoute(
        path: '/chien/modifier',
        name: AppRoute.dogEdit.name,
        builder: (context, state) => const DogFormScreen(isEditing: true),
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

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'common/exceptions/async_error_logger.dart';
import 'common/exceptions/error_logger.dart';
import 'common/utils/font_licenses.dart';
import 'sentry.dart';

void appRunner() async {
  final widgetsBinding = SentryWidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('fr_FR', null);
  registerFontLicenses();

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final container = ProviderContainer(observers: [AsyncErrorLogger()]);

  final errorLogger = container.read(errorLoggerProvider);

  // * Register error handlers. For more info, see:
  // * https://docs.flutter.dev/testing/errors
  registerErrorHandlers(errorLogger);

  runApp(
    SentryWidget(
      child: UncontrolledProviderScope(
        container: container,
        child: const MyApp(),
      ),
    ),
  );
}

void main() async {
  SentryWidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  if (kReleaseMode) {
    // calls appRunner with Sentry error handling enabled
    await sentryInit();
    return;
  }

  appRunner();
}

void registerErrorHandlers(ErrorLogger errorLogger) {
  // * Show some error UI if any uncaught exception happens
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    errorLogger.logError(details.exception, details.stack);
  };
  // * Handle errors from the underlying platform/OS
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    errorLogger.logError(error, stack);
    return true;
  };
  // * Show some error UI when any widget in the app fails to build
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text('An error occurred'),
      ),
      body: Center(child: Text(details.toString())),
    );
  };
}

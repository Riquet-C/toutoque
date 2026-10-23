import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void ignoreOverflowErrors(
  FlutterErrorDetails details, {
  bool forceReport = false,
}) {
  bool ifIsOverflowError = false;
  bool isUnableToLoadAsset = false;

  // Detect overflow error.
  var exception = details.exception;
  if (exception is FlutterError) {
    ifIsOverflowError = !exception.diagnostics.any(
      (e) => e.value.toString().startsWith("A RenderFlex overflowed by"),
    );
    isUnableToLoadAsset = !exception.diagnostics.any(
      (e) => e.value.toString().startsWith("Unable to load asset"),
    );
  }

  // Ignore if is overflow error.
  if (ifIsOverflowError || isUnableToLoadAsset) {
    debugPrint('Ignored Error');
  } else {
    FlutterError.dumpErrorToConsole(details, forceReport: forceReport);
  }
}

Future<void> withIgnoredOverflowErrors(Future<void> Function() body) async {
  final oldHandler = FlutterError.onError;
  FlutterError.onError = ignoreOverflowErrors;

  addTearDown(() {
    FlutterError.onError = oldHandler;
  });

  await body();
}

Future waitForAppReady() async {
  dotenv.loadFromString(envString: 'SENTRY_DSN=');

  await initializeDateFormatting('fr_FR', null);
}

Future<void> waitForWidget(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));

    if (finder.evaluate().isNotEmpty) return;
  }

  final rootElement = tester.binding.rootElement;
  if (rootElement != null) {
    final tree = rootElement.toStringDeep(minLevel: DiagnosticLevel.info);
    debugPrint('Widget tree:\n$tree');
  }
  throw Exception('Widget not found: $finder');
}

Future<void> waitForMissingWidget(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));

    if (finder.evaluate().isEmpty) return;
  }

  final rootElement = tester.binding.rootElement;
  if (rootElement != null) {
    final tree = rootElement.toStringDeep(minLevel: DiagnosticLevel.info);
    debugPrint('Widget tree:\n$tree');
  }
  throw Exception('Widget found: $finder');
}

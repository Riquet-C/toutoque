import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../main.dart';
import 'common/exceptions/app_exception.dart';

bool _isUserFacingError(SentryEvent event) => event.throwable is AppException;

Future<void> sentryInit() async {
  final dsn = dotenv.env['SENTRY_DSN']?.trim();
  if (dsn == null || dsn.isEmpty) {
    appRunner();
    return;
  }

  return SentryFlutter.init((SentryFlutterOptions options) {
    options.attachScreenshot = true;
    options.anrEnabled = true;
    options.dsn = dsn;

    options.beforeSend = (event, hint) {
      if (_isUserFacingError(event)) return null;

      if (event.exceptions?.isNotEmpty == true) {
        final exception = event.exceptions!.first;
        if (exception.type == 'CancellationException') {
          return null;
        }
      }
      return event;
    };
    options.tracesSampleRate = .1;
  }, appRunner: () => appRunner());
}

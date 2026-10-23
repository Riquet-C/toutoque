import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_exception.dart';
import 'error_logger.dart';

/// Error logger class to keep track of all AsyncError states that are set
/// by the controllers in the app
final class AsyncErrorLogger extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    final errorLogger = context.container.read(errorLoggerProvider);
    final error = _findError(newValue);
    if (error != null) {
      final appException = _extractAppException(error.error);
      if (appException != null) {
        errorLogger.logAppException(appException);
      } else {
        errorLogger.logError(error.error, error.stackTrace);
      }
    }
  }

  AppException? _extractAppException(Object? error) {
    return error is AppException ? error : null;
  }

  AsyncError<dynamic>? _findError(Object? value) {
    if (value is AsyncError) {
      return value;
    } else {
      return null;
    }
  }
}

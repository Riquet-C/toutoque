import '../../l10n/app_localizations.dart';
import '../exceptions/app_exception.dart';

class AppExceptionTranslator {
  const AppExceptionTranslator._();

  static String translate(AppException exception, AppLocalizations l10n) {
    return switch (exception) {
      _ => l10n.errorGeneric,
    };
  }
}

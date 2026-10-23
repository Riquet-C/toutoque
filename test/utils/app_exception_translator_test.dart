import 'package:dog_ration/common/exceptions/app_exception.dart';
import 'package:dog_ration/common/utils/app_exception_translator.dart';
import 'package:dog_ration/l10n/app_localizations_fr.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnknownException extends AppException {
  _UnknownException() : super('unknown-code');
}

void main() {
  final l10n = AppLocalizationsFr();

  test('an unknown exception falls back to errorGeneric', () {
    expect(
      AppExceptionTranslator.translate(_UnknownException(), l10n),
      l10n.errorGeneric,
    );
  });
}

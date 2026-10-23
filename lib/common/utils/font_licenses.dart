import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The SIL Open Font License asks for its text to ship with the fonts.
const _fontLicenseAssets = {
  'Fredoka': 'assets/fonts/Fredoka-OFL.txt',
  'Hanken Grotesk': 'assets/fonts/HankenGrotesk-OFL.txt',
};

void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: family, value: asset)
        in _fontLicenseAssets.entries) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(asset));
    }
  });
}

import '../../../l10n/app_localizations.dart';
import '../../../utils/grams.dart';
import '../domain/food.dart';

const _gramsPerKilogram = 1000;

/// "2 paquets de 1 kg".
String packageCountLabel(AppLocalizations l10n, Package package, int count) =>
    switch (package.kind) {
      PackageKind.bag => l10n.packageBag(count, package.sizeLabel),
      PackageKind.packet => l10n.packagePacket(count, package.sizeLabel),
      PackageKind.jar => l10n.packageJar(count, package.sizeLabel),
      PackageKind.can => l10n.packageCan(count, package.sizeLabel),
      PackageKind.bottle => l10n.packageBottle(count, package.sizeLabel),
    };

/// "paquets de 1 kg", to sit under a large count.
String packageUnitLabel(AppLocalizations l10n, Package package, int count) =>
    switch (package.kind) {
      PackageKind.bag => l10n.packageBagUnit(count, package.sizeLabel),
      PackageKind.packet => l10n.packagePacketUnit(count, package.sizeLabel),
      PackageKind.jar => l10n.packageJarUnit(count, package.sizeLabel),
      PackageKind.can => l10n.packageCanUnit(count, package.sizeLabel),
      PackageKind.bottle => l10n.packageBottleUnit(count, package.sizeLabel),
    };

/// "640 g", or "4,4 kg" from a kilogram on.
String weightLabel(AppLocalizations l10n, double grams) {
  if (grams < _gramsPerKilogram) {
    return l10n.gramsWithUnit(formatGrams(grams));
  }
  return l10n.kilogramsWithUnit(
    formatGrams(grams / _gramsPerKilogram, decimals: 1),
  );
}

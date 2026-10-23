import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'flutter_test_config.dart';

void main() async {
  testGoldens('{{Name}} should look correct', (tester) async {
    // définition des taille d'écrans à tester
    final builder = DeviceBuilder()
      ..overrideDevicesForAllScenarios(devices: [
        Device.phone,
        Device.iphone11,
        Device.tabletPortrait,
      ])
      // définition des scénarios : ProviderScope requis pour charger une vue avec Riverpod
      ..addScenario(
        widget: ProviderScope(child: {{Name}}()),
        name: 'First {{Name}} scenario',
      )
      ..addScenario(
        widget: ProviderScope(child: {{Name}}()),
        name: 'Second {{Name}} scenario',
        onCreate: (scenarioWidgetKey) async {
          // création d'un scénario avec des clics, voir https://docs.flutter.dev/cookbook/testing/widget/introduction#5-search-for-our-widget-using-a-finder
          final finder = find.descendant(
            of: find.byKey(scenarioWidgetKey),
            matching: find.byIcon(Icons.menu),
          );

          expect(finder, findsOneWidget);

          await tester.tap(finder);
        },
      );

    await tester.pumpDeviceBuilder(builder);

    // génération du ou des screens
    await screenMatchesGolden(tester, '{{name}}_view');
  });
}

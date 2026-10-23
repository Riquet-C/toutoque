import 'package:golden_toolkit/golden_toolkit.dart';

import 'flutter_test_config.dart';

void main() async {
  testGoldens('{{Name}} should look correct', (tester) async {
    // déclaration de notre grille
    final builder = GoldenBuilder.grid(columns: 3, widthToHeightRatio: 2)

      // ajout des scénarii
      ..addScenario('First {{name}} scenario', {{Name}}())
      ..addScenario(
          'Second {{name}} scenario',
          {{Name}}());

    // configuration du thème de l'app
    await tester.pumpWidgetBuilder(builder.build(), wrapper: appWrapper);

    // génération du ou des screens
    await screenMatchesGolden(
      tester,
      '{{name}}s',
    );

    // if we want to test animated things we need to use a customPump
    //await screenMatchesGolden(
    //  tester,
    //  '{{name}}s500ms',
    //  customPump: (tester) => tester.pump(const Duration(milliseconds: 500)),
    //);
  });
}


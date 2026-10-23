import 'package:flutter/material.dart';
import 'package:dog_ration/common/widgets/custom_button.dart';
import 'package:dog_ration/constants/colors.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_helpers.dart';

void main() {
  Color? labelColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color;

  group('CustomButton label', () {
    testWidgets('a transparent button writes in the accent', (tester) async {
      await pumpWidget(
        tester,
        child: CustomButton(
          'Passer',
          onTap: () {},
          background: ButtonBackground.transparent,
        ),
      );

      expect(labelColor(tester, 'Passer'), AppPalette.light.accent);
    });

    testWidgets('a plain danger button writes in onErrorRed', (tester) async {
      await pumpWidget(
        tester,
        child: CustomButton('Supprimer', onTap: () {}, type: ButtonType.danger),
      );

      expect(labelColor(tester, 'Supprimer'), onErrorRed);
    });

    testWidgets('a plain basic button writes in onAccent', (tester) async {
      await pumpWidget(tester, child: CustomButton('Continuer', onTap: () {}));

      expect(labelColor(tester, 'Continuer'), AppPalette.light.onAccent);
    });
  });
}

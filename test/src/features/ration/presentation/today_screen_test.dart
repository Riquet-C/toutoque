import 'package:dog_ration/features/ration/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

const _scrollStep = 200.0;

/// An iPhone 15 screen, so the whole Today screen fits.
const _phoneSize = Size(1179, 2556);
const _phonePixelRatio = 3.0;

void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = _phoneSize;
  tester.view.devicePixelRatio = _phonePixelRatio;
  addTearDown(tester.view.reset);
}

Finder _richText(String text) => find.text(text, findRichText: true);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  testWidgets('shows the first meal of the day and its bowl', (tester) async {
    _usePhoneScreen(tester);
    await pumpWidget(tester, child: const TodayScreen());

    expect(find.text('Matin pour Charly'), findsOneWidget);
    expect(find.textContaining('Repas 1 sur 3'), findsOneWidget);
    expect(_richText('305 g'), findsOneWidget);
    expect(_richText('259 g'), findsOneWidget);
    expect(find.text('Dinde, riz, haricots verts'), findsOneWidget);
    expect(_richText('3,9 g'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Taurine'),
      _scrollStep,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Taurine'), findsOneWidget);
    expect(find.text('1\u00A0g'), findsOneWidget);
    expect(find.text('L-carnitine'), findsOneWidget);
    expect(find.text('2,5\u00A0g'), findsOneWidget);
  });

  testWidgets('serving a meal moves on to the next one', (tester) async {
    _usePhoneScreen(tester);
    await pumpWidget(tester, child: const TodayScreen());

    await tester.tap(find.text('Repas servi'));
    await tester.pumpAndSettle();

    expect(find.text('Midi pour Charly'), findsOneWidget);
    expect(find.bySemanticsLabel('Matin, servi'), findsOneWidget);
  });
}

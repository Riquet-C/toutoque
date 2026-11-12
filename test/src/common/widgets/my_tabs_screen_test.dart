import 'package:dog_ration/common/widgets/my_tabs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../test_helpers.dart';

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  testWidgets('the meat weight survives a visit to another tab', (
    tester,
  ) async {
    await pumpWidget(tester, child: const MyTabsScreen());

    await _openTab(tester, 'Lot');
    await tester.enterText(find.byType(TextField), '4000');
    await tester.pump();
    await _openTab(tester, 'Courses');
    await _openTab(tester, 'Lot');

    expect(find.text('4000'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });
}

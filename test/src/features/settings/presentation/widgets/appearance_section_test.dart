import 'package:flutter/material.dart';
import 'package:dog_ration/features/settings/presentation/widgets/appearance_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../../test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
  });

  group('AppearanceSection', () {
    testWidgets('offers the three theme modes', (tester) async {
      await pumpWidget(tester, child: const AppearanceSection());

      expect(find.text('Système'), findsOneWidget);
      expect(find.text('Clair'), findsOneWidget);
      expect(find.text('Sombre'), findsOneWidget);
    });

    testWidgets('picking a mode selects it', (tester) async {
      await pumpWidget(tester, child: const AppearanceSection());

      await tester.tap(find.text('Sombre'));
      await tester.pumpAndSettle();

      final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(button.selected, {ThemeMode.dark});
    });
  });
}

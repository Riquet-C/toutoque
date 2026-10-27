import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../constants/colors.dart';
import '../../features/ration/presentation/batch_screen.dart';
import '../../features/ration/presentation/shopping_screen.dart';
import '../../features/ration/presentation/today_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../l10n/app_localizations.dart';
import 'my_tabs_provider.dart';

enum MyTab {
  home("assets/icons/tabbar/home.svg"),
  batch("assets/icons/tabbar/batch.svg"),
  shopping("assets/icons/tabbar/shopping.svg"),
  settings("assets/icons/tabbar/params.svg");

  const MyTab(this.iconPath);

  final String iconPath;

  String label(AppLocalizations l10n) => switch (this) {
    MyTab.home => l10n.tabHome,
    MyTab.batch => l10n.tabBatch,
    MyTab.shopping => l10n.tabShopping,
    MyTab.settings => l10n.tabSettings,
  };

  Widget get screen => switch (this) {
    MyTab.home => const TodayScreen(),
    MyTab.batch => const BatchScreen(),
    MyTab.shopping => const ShoppingScreen(),
    MyTab.settings => const SettingsScreen(),
  };
}

class MyTabsScreen extends ConsumerWidget {
  const MyTabsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(myTabsProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        // Keeps every tab alive, so what was typed in one survives a visit to
        // another.
        body: IndexedStack(
          index: selectedTab.index,
          children: [for (final tab in MyTab.values) tab.screen],
        ),
        bottomNavigationBar: _TabBar(
          selected: selectedTab,
          onSelected: ref.read(myTabsProvider.notifier).selectTab,
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.selected, required this.onSelected});

  final MyTab selected;
  final ValueChanged<MyTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.hairline)),
      ),
      child: NavigationBar(
        selectedIndex: selected.index,
        onDestinationSelected: (index) => onSelected(MyTab.values[index]),
        destinations: [
          for (final tab in MyTab.values)
            NavigationDestination(
              icon: _TabIcon(tab.iconPath),
              label: tab.label(l10n),
            ),
        ],
      ),
    );
  }
}

/// An SVG that takes the colour and size the navigation bar gives its icons.
class _TabIcon extends StatelessWidget {
  const _TabIcon(this.assetPath);

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);

    return SvgPicture.asset(
      assetPath,
      width: iconTheme.size,
      height: iconTheme.size,
      colorFilter: ColorFilter.mode(iconTheme.color!, BlendMode.srcIn),
    );
  }
}

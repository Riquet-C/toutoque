import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';
import '../../features/ration/presentation/batch_screen.dart';
import '../../features/ration/presentation/shopping_screen.dart';
import '../../features/ration/presentation/today_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../l10n/app_localizations.dart';
import '../utils/widget_utils.dart';
import 'my_tabs_provider.dart';

enum MyTab {
  home,
  batch,
  shopping,
  settings;

  static MyTab fromIndex(int index) {
    return MyTab.values[index];
  }

  TabInfo info(AppLocalizations l10n) {
    switch (this) {
      case MyTab.home:
        return TabInfo("assets/icons/tabbar/home.svg", l10n.tabHome, 25);
      case MyTab.batch:
        return TabInfo("assets/icons/tabbar/batch.svg", l10n.tabBatch, 25);
      case MyTab.shopping:
        return TabInfo(
          "assets/icons/tabbar/shopping.svg",
          l10n.tabShopping,
          25,
        );
      case MyTab.settings:
        return TabInfo("assets/icons/tabbar/params.svg", l10n.tabSettings, 25);
    }
  }

  Widget get screen {
    switch (this) {
      case MyTab.home:
        return const TodayScreen();
      case MyTab.batch:
        return const BatchScreen();
      case MyTab.shopping:
        return const ShoppingScreen();
      case MyTab.settings:
        return const SettingsScreen();
    }
  }
}

/// Helper class to store tab UI metadata.
/// Encapsulates the icon and label for each tab in a reusable structure.
class TabInfo {
  /// The icon to display for the tab.
  final String iconPath;

  /// The text label to display for the tab.
  final String label;

  /// The size for each icon (if we put the same at every icon, some look like bigger than other)
  final double iconSize;

  const TabInfo(this.iconPath, this.label, this.iconSize);
}

class MyTabsScreen extends HookConsumerWidget {
  const MyTabsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the current selected tab from the provider
    final selectedTab = ref.watch(myTabsProvider);
    final palette = context.palette;
    final l10n = AppLocalizations.of(context)!;

    // Use hooks to create and manage the TabController
    final tabController = useTabController(
      initialLength: MyTab.values.length,
      initialIndex: selectedTab.index,
    );

    // Listen for tab changes from UI and update the provider
    useEffect(() {
      void listener() {
        final newTabIndex = tabController.index;
        final currentTab = selectedTab;

        // Only update if the tab has changed
        if (newTabIndex != currentTab.index) {
          // we can't do it during build phase so we use postFrameCallback
          postFrameCallback(() {
            // Double-check we're still mounted before updating state
            if (context.mounted) {
              final newTab = MyTab.fromIndex(newTabIndex);
              ref.read(myTabsProvider.notifier).selectTab(newTab);
            }
          });
        }
      }

      tabController.addListener(listener);
      return () => tabController.removeListener(listener);
    }, [tabController, selectedTab]);

    // Update tab controller when selected tab changes from provider
    useEffect(() {
      if (tabController.index != selectedTab.index) {
        tabController.animateTo(selectedTab.index);
      }
      return null;
    }, [selectedTab]);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: TabBarView(
          controller: tabController,
          physics: const NeverScrollableScrollPhysics(),
          children: MyTab.values.map((tab) => tab.screen).toList(),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sizes.p16),
          child: TabBar(
            controller: tabController,
            tabs: MyTab.values.map((tab) {
              final info = tab.info(l10n);
              return Tab(
                child: SizedBox(
                  width:
                      MediaQuery.of(context).size.width / MyTab.values.length,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.p16,
                          vertical: Sizes.p4,
                        ),
                        decoration: BoxDecoration(
                          color: selectedTab == tab
                              ? palette.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: SizedBox(
                          height: 28,
                          child: SvgPicture.asset(
                            info.iconPath,
                            width: info.iconSize,
                            height: info.iconSize,
                            colorFilter: ColorFilter.mode(
                              selectedTab == tab
                                  ? palette.onAccent
                                  : palette.onGround,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                      gapH4,
                      Flexible(
                        child: Text(
                          info.label,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                color: palette.onGround,
                                fontWeight: selectedTab == tab
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            indicatorPadding: EdgeInsets.symmetric(vertical: Sizes.p12),
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            indicatorColor: Colors.transparent,
            labelPadding: EdgeInsets.only(
              bottom: max(
                kDefaultSmallPadding,
                MediaQuery.of(context).padding.bottom,
              ),
              top: kDefaultTinyPadding,
            ),
            labelColor: palette.onAccent,
            unselectedLabelColor: palette.onGround,
          ),
        ),
      ),
    );
  }
}

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'my_tabs_screen.dart';

part 'my_tabs_provider.g.dart';

@riverpod
class MyTabs extends _$MyTabs {
  @override
  MyTab build() {
    return MyTab.home; // Default tab
  }

  void selectTab(MyTab tab) {
    state = tab;
  }
}

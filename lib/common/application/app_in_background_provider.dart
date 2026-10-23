import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppInBackgroundNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  // should only be called from the main.dart FGBGNotifier
  void set(FGBGType type) {
    state = type == FGBGType.background;

    emitEvents(type);
  }

  // add here all events that should be triggered when the app goes to background or foreground
  Future<void> emitEvents(FGBGType type) async {}
}

final appInBackgroundProvider = NotifierProvider<AppInBackgroundNotifier, bool>(
  AppInBackgroundNotifier.new,
);

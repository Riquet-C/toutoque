import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../utils/widget_utils.dart';

mixin WatchInputs {
  /// Watches a list of inputs and calls the callback function when any of them change.
  /// Also disposes the listeners when the widget is disposed.
  /// Works only in a [HookWidget] or [HookConsumerWidget].
  ValueNotifier<bool> watchValidInputs(
    List<dynamic> inputsToWatch,
    Function(ValueNotifier<bool>) callback,
  ) {
    final valid = useState(false);

    onFirstBuild(
      () {
        for (var element in inputsToWatch) {
          element.addListener(() => callback(valid));
        }
      },
      onDispose: () {
        for (var element in inputsToWatch) {
          element.removeListener(() => callback(valid));
        }
      },
    );

    return valid;
  }
}

import 'package:flutter/widgets.dart';

/// The iOS number pad has no return key: tapping elsewhere is the way out.
void dismissKeyboard(PointerDownEvent _) =>
    FocusManager.instance.primaryFocus?.unfocus();

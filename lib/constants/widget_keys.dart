import 'package:flutter/foundation.dart';

enum WidgetKeys {
  // Dialogs
  dialogDefault('dialogDefault'),

  // Error widget
  errorTitle('errorTitle'),
  errorMessage('errorMessage');

  const WidgetKeys(this.value);
  final String value;

  Key get key => Key(value);
}

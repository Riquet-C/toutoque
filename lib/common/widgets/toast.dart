import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../l10n/app_localizations.dart';
import '../exceptions/app_exception.dart';
import '../utils/app_exception_translator.dart';

void showToast({
  required String title,
  String? description,
  ToastificationType? type = ToastificationType.info,
  Duration? autoCloseDuration = const Duration(seconds: 5),
  Icon? icon = const Icon(Icons.info),
  BuildContext? context,
}) {
  toastification.show(
    context: context,
    type: type,
    style: ToastificationStyle.minimal,
    title: Text(title),
    description: description != null && description.isNotEmpty
        ? Text(description)
        : null,
    alignment: Alignment.topLeft,
    autoCloseDuration: const Duration(seconds: 5),
    icon: icon,
    borderRadius: BorderRadius.circular(6.0),
    dragToClose: true,
  );
}

void showErrorToast(
  dynamic error, {
  BuildContext? context,
  String? title,
  Icon? icon,
}) {
  final l10n = context != null ? AppLocalizations.of(context) : null;

  showToast(
    title: title ?? _extractErrorTitle(error, l10n),
    description: _extractErrorDescription(error, l10n),
    type: ToastificationType.error,
    icon: const Icon(Icons.error),
    context: context,
  );
}

String _extractErrorTitle(dynamic error, AppLocalizations? l10n) {
  if (error is AppException && l10n != null) {
    return AppExceptionTranslator.translate(error, l10n);
  }

  return l10n?.errorGenericTitle ?? 'Erreur';
}

String? _extractErrorDescription(dynamic error, AppLocalizations? l10n) {
  if (error is AppException && l10n != null) return null;
  return error.toString();
}

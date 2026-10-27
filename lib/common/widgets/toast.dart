import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';
import '../../l10n/app_localizations.dart';
import '../exceptions/app_exception.dart';
import '../utils/app_exception_translator.dart';

/// Confirms something went through, like a batch put in the freezer.
void showToast(BuildContext context, {required String title}) {
  _show(
    context,
    _Toast(
      icon: Icons.check_circle_rounded,
      iconColor: context.palette.completed,
      title: title,
    ),
  );
}

void showErrorToast(BuildContext context, Object? error) {
  final l10n = AppLocalizations.of(context)!;
  final isKnown = error is AppException;

  _show(
    context,
    _Toast(
      icon: Icons.error_rounded,
      iconColor: errorRed,
      title: isKnown
          ? AppExceptionTranslator.translate(error, l10n)
          : l10n.errorGenericTitle,
      description: isKnown ? null : error.toString(),
    ),
  );
}

void _show(BuildContext context, _Toast toast) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: toast));
}

class _Toast extends StatelessWidget {
  const _Toast({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.description,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = this.description;

    return Row(
      children: [
        Icon(icon, color: iconColor),
        gapW12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: textTheme.titleSmall),
              if (description != null)
                Text(description, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

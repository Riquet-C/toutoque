import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';
import '../../l10n/app_localizations.dart';
import 'number_field.dart';

/// A number the user can change, with what makes a value acceptable.
class NumberSetting {
  const NumberSetting({
    required this.label,
    required this.unit,
    required this.initialValue,
    this.validate,
  });

  final String label;
  final String unit;
  final double initialValue;

  /// Returns why a value is refused, or null when it is fine.
  final String? Function(double value)? validate;
}

Future<void> showNumberEditSheet(
  BuildContext context,
  NumberSetting setting,
  Future<void> Function(double value) onSave,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.ground,
    builder: (_) => _NumberEditSheet(setting: setting, onSave: onSave),
  );
}

class _NumberEditSheet extends HookWidget {
  const _NumberEditSheet({required this.setting, required this.onSave});

  final NumberSetting setting;
  final Future<void> Function(double value) onSave;

  @override
  Widget build(BuildContext context) {
    final value = useState<double?>(setting.initialValue);
    final typed = value.value;
    final error = typed == null ? null : setting.validate?.call(typed);
    final canSave = typed != null && typed > 0 && error == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        kDefaultPadding,
        0,
        kDefaultPadding,
        kDefaultPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(setting.label, style: Theme.of(context).textTheme.headlineLarge),
          gapH16,
          NumberField(
            label: setting.label,
            unit: setting.unit,
            initialValue: setting.initialValue,
            errorText: error,
            onChanged: (typedValue) => value.value = typedValue,
          ),
          gapH16,
          FilledButton(
            onPressed: canSave
                ? () async {
                    await onSave(typed);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                : null,
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
  }
}

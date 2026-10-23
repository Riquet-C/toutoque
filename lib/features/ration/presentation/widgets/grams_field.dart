import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';

/// A weight typed in grams, shown as large as the figures it changes.
class GramsField extends StatelessWidget {
  const GramsField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialGrams,
  });

  final String label;
  final ValueChanged<double?> onChanged;
  final double? initialGrams;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final initialGrams = this.initialGrams;

    return TextFormField(
      initialValue: initialGrams?.round().toString(),
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: textTheme.displaySmall,
      decoration: InputDecoration(
        labelText: label,
        suffixText: AppLocalizations.of(context)!.gramsUnit,
        filled: true,
        fillColor: palette.raised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.p20),
          borderSide: BorderSide(
            color: palette.onGroundTertiary,
            width: Sizes.p1,
          ),
        ),
      ),
      onChanged: (text) => onChanged(double.tryParse(text)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/keyboard.dart';

/// A whole number typed with its unit, shown as large as the figures it
/// changes.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.unit,
    required this.onChanged,
    this.initialValue,
    this.errorText,
  });

  final String label;
  final String unit;
  final ValueChanged<double?> onChanged;
  final double? initialValue;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final initialValue = this.initialValue;

    return TextFormField(
      initialValue: initialValue?.round().toString(),
      autofocus: true,
      keyboardType: TextInputType.number,
      onTapOutside: dismissKeyboard,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: textTheme.displaySmall,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        errorText: errorText,
      ),
      onChanged: (text) => onChanged(double.tryParse(text)),
    );
  }
}

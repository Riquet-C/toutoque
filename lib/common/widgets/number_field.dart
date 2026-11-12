import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/grams.dart';
import '../utils/keyboard.dart';

final _decimalNumber = RegExp(r'^\d*[,.]?\d?');

/// A number typed with its unit, shown as large as the figures it changes.
/// Whole unless [allowsDecimal], which accepts one decimal, comma or point.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.unit,
    required this.onChanged,
    this.initialValue,
    this.errorText,
    this.allowsDecimal = false,
    this.autofocus = true,
  });

  final String label;
  final String unit;
  final ValueChanged<double?> onChanged;
  final double? initialValue;
  final String? errorText;
  final bool allowsDecimal;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final initialValue = this.initialValue;

    return TextFormField(
      initialValue: initialValue == null
          ? null
          : allowsDecimal
          ? formatKilograms(initialValue)
          : initialValue.round().toString(),
      autofocus: autofocus,
      keyboardType: TextInputType.numberWithOptions(decimal: allowsDecimal),
      onTapOutside: dismissKeyboard,
      inputFormatters: [
        allowsDecimal
            ? FilteringTextInputFormatter.allow(_decimalNumber)
            : FilteringTextInputFormatter.digitsOnly,
      ],
      style: textTheme.displaySmall,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        errorText: errorText,
      ),
      onChanged: (text) =>
          onChanged(double.tryParse(text.replaceAll(',', '.'))),
    );
  }
}

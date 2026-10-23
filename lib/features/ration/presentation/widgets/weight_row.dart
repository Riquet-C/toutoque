import 'package:flutter/material.dart';

import '../../../../constants/app_sizes.dart';
import 'gram_figure.dart';

/// A food and its weight, the figure aligned right like on a scale.
class WeightRow extends StatelessWidget {
  const WeightRow({
    super.key,
    required this.name,
    required this.grams,
    this.hint,
    this.decimals = 0,
  });

  final String name;
  final String? hint;
  final double grams;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sizes.p4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: textTheme.bodyLarge),
                if (hint != null) Text(hint, style: textTheme.bodySmall),
              ],
            ),
          ),
          GramFigure(
            grams: grams,
            decimals: decimals,
            style: textTheme.displaySmall,
          ),
        ],
      ),
    );
  }
}

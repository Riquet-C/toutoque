import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';

/// A weight shown like on a kitchen scale: a large figure, a small unit.
class GramFigure extends StatelessWidget {
  const GramFigure({
    super.key,
    required this.grams,
    required this.style,
    this.decimals = 0,
  });

  final double grams;
  final TextStyle? style;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final unitStyle = Theme.of(context).textTheme.labelMedium;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: formatGrams(grams, decimals: decimals),
            style: style,
          ),
          TextSpan(
            text: ' ${AppLocalizations.of(context)!.gramsUnit}',
            style: unitStyle,
          ),
        ],
      ),
    );
  }
}

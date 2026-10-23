import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';
import '../../l10n/app_localizations.dart';

/// A count with a large figure between a minus and a plus button.
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.count,
    required this.caption,
    required this.onChanged,
    this.min = 0,
  });

  final int count;
  final String caption;
  final ValueChanged<int> onChanged;
  final int min;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.p16,
        vertical: Sizes.p12,
      ),
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(Sizes.p24),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: l10n.stepperDecrease,
            onPressed: count > min ? () => onChanged(count - 1) : null,
          ),
          Expanded(
            child: Column(
              children: [
                Text('$count', style: textTheme.displayMedium),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: l10n.stepperIncrease,
            onPressed: () => onChanged(count + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: Sizes.p24,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(Sizes.p48),
        side: BorderSide(color: palette.onGroundTertiary, width: Sizes.p1),
      ),
    );
  }
}

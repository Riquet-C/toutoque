import 'package:flutter/material.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../meal_slot.dart';

class MealSelector extends StatelessWidget {
  const MealSelector({
    super.key,
    required this.slots,
    required this.selectedIndex,
    required this.servedIndexes,
    required this.onSelected,
  });

  final List<MealSlot> slots;
  final int selectedIndex;
  final Set<int> servedIndexes;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, slot) in slots.indexed) ...[
          if (index > 0) gapW8,
          Expanded(
            child: _MealChip(
              label: slot.label(AppLocalizations.of(context)!),
              isSelected: index == selectedIndex,
              isServed: servedIndexes.contains(index),
              onTap: () => onSelected(index),
            ),
          ),
        ],
      ],
    );
  }
}

class _MealChip extends StatelessWidget {
  const _MealChip({
    required this.label,
    required this.isSelected,
    required this.isServed,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isServed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textStyle = Theme.of(context).textTheme.labelMedium!;
    final foreground = isSelected
        ? palette.onAccent
        : isServed
        ? palette.completed
        : palette.onGroundSecondary;
    final shape = StadiumBorder(
      side: isSelected || isServed
          ? BorderSide.none
          : BorderSide(color: palette.hairline, width: Sizes.p1),
    );

    return Semantics(
      selected: isSelected,
      button: true,
      label: isServed ? AppLocalizations.of(context)!.mealServed(label) : label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? palette.accent : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: Sizes.p48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isServed) ...[
                  Icon(Icons.check_rounded, size: Sizes.p17, color: foreground),
                  gapW4,
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      color: foreground,
                      fontWeight: isSelected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

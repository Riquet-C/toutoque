import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';

class Choice<T> {
  const Choice({required this.value, required this.label, this.hint});

  final T value;
  final String label;
  final String? hint;
}

/// Exclusive choices stacked as cards, for options too long for pills.
class ChoiceList<T> extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final List<Choice<T>> choices;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.p8,
      children: [
        for (final choice in choices)
          _ChoiceCard(
            label: choice.label,
            hint: choice.hint,
            isSelected: choice.value == selected,
            onTap: () => onSelected(choice.value),
          ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.hint,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String? hint;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.p20),
      side: BorderSide(
        color: isSelected ? palette.onAccent : palette.hairline,
        width: Sizes.p1,
      ),
    );

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? palette.accent : palette.raised,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Sizes.p20,
              vertical: Sizes.p14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodyLarge!.copyWith(
                    color: isSelected ? palette.onAccent : palette.onGround,
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
                ),
                if (hint != null)
                  Text(
                    hint,
                    style: textTheme.bodySmall!.copyWith(
                      color: isSelected
                          ? palette.onAccent
                          : palette.onGroundSecondary,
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

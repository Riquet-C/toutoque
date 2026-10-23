import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';

class PillSegment<T> {
  const PillSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// A row of exclusive choices on a raised track, the chosen one filled with
/// the accent.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
  });

  final List<PillSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(Sizes.p4),
      decoration: ShapeDecoration(
        color: palette.raised,
        shape: StadiumBorder(
          side: BorderSide(color: palette.hairline, width: Sizes.p1),
        ),
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: _Pill(
                label: segment.label,
                isSelected: segment.value == selected,
                onTap: () => onSelected(segment.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textStyle = Theme.of(context).textTheme.labelMedium!;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? palette.accent : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: Sizes.p40,
            child: Center(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  color: isSelected
                      ? palette.onAccent
                      : palette.onGroundSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

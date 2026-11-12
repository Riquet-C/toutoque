import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';

/// Rows of settings on one raised card, split by hairlines.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: palette.raised,
      borderRadius: BorderRadius.circular(Sizes.p24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(
                height: Sizes.p1,
                indent: Sizes.p20,
                endIndent: Sizes.p20,
                color: palette.hairline,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// A setting that opens its editor when tapped.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.hint,
  });

  final String label;
  final String? value;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final value = this.value;
    final hint = this.hint;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.p20,
          vertical: Sizes.p16,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.bodyLarge),
                  if (hint != null) Text(hint, style: textTheme.bodySmall),
                ],
              ),
            ),
            if (value != null) ...[
              gapW12,
              Text(value, style: textTheme.titleMedium),
            ],
            gapW8,
            Icon(
              Icons.chevron_right_rounded,
              color: context.palette.onGroundTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

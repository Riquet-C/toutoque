import 'package:flutter/material.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/shopping_list.dart';
import '../purchase_labels.dart';

const _checkCircleSize = 28.0;
const _checkCircleBorderWidth = 2.0;

class ShoppingRow extends StatelessWidget {
  const ShoppingRow({super.key, required this.item, required this.onTap});

  final ShoppingItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final daysLeft = item.daysLeft.floor();
    final isRunningOut = item.isNeeded;

    return Semantics(
      button: true,
      label: l10n.restockAction(item.food.name),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Sizes.p16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Sizes.p12),
          child: Row(
            children: [
              const _CheckCircle(),
              gapW16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.food.name, style: textTheme.bodyLarge),
                    Text(
                      l10n.stockDaysLeft(daysLeft),
                      style: isRunningOut
                          ? textTheme.labelSmall!.copyWith(
                              color: context.palette.onGround,
                              fontWeight: FontWeight.w600,
                            )
                          : textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (isRunningOut) ...[
                gapW12,
                Text(_quantityToBuy(l10n), style: textTheme.titleSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _quantityToBuy(AppLocalizations l10n) {
    final package = item.food.package;
    final packages = item.packagesToBuy;
    if (package == null || packages == null) {
      return weightLabel(l10n, item.gramsToBuy);
    }
    return packageCountLabel(l10n, package, packages);
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _checkCircleSize,
      height: _checkCircleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: context.palette.onGroundTertiary,
          width: _checkCircleBorderWidth,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:dog_ration/common/widgets/custom_button.dart';
import 'package:go_router/go_router.dart';

import '../../constants/app_sizes.dart';
import '../../routing/app_router.dart';

/// Placeholder widget showing a message and CTA to go back to the home screen.
class EmptyPlaceholderWidget extends StatelessWidget {
  const EmptyPlaceholderWidget({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Sizes.p16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              message,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            gapH36,
            CustomButton(
              'Go Home',
              onTap: () => context.goNamed(AppRoute.start.name),
            ),
          ],
        ),
      ),
    );
  }
}

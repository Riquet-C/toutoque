import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/app_sizes.dart';
import 'package_info_provider.dart';

class VersionWidget extends ConsumerWidget {
  const VersionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(packageInfoProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultSmallPadding),
        child: packageInfo.when(
          data: (info) => Text(
            'Version: ${info.version}+${info.buildNumber}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          loading: () => const SizedBox.shrink(),
          error: (err, _) => Text(err.toString()),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../constants/app_sizes.dart';
import '../../config/presentation/version.dart';
import 'widgets/appearance_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: kDefaultPaddingAll,
          child: Column(
            children: [AppearanceSection(), gapH20, VersionWidget()],
          ),
        ),
      ),
    );
  }
}

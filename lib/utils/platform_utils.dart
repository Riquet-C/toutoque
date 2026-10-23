import 'package:flutter/foundation.dart';

import 'test_environment_web.dart'
    if (dart.library.io) 'test_environment_mobile.dart';

class PlatformUtils {
  // Get operating system string compatible with all platforms
  static String get operatingSystem {
    if (kIsWeb) return 'web';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.fuchsia:
        return 'fuchsia';
    }
  }

  // Additional useful platform checks
  static bool get isWeb => kIsWeb;
  static bool get isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  static bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  static bool get isRunningTests {
    if (kIsWeb) return false;

    // For mobile/desktop, we need to avoid importing dart:io directly
    // So we'll use the conditional import approach above
    return TestEnvironment.check();
  }
}

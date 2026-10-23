import 'dart:io';

class TestEnvironment {
  static bool check() => Platform.environment.containsKey('FLUTTER_TEST');
}

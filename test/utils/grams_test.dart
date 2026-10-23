import 'package:dog_ration/utils/grams.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatGrams', () {
    expect(formatGrams(305), '305');
    expect(formatGrams(3742), '3 742');
    expect(formatGrams(3.9, decimals: 1), '3,9');
    expect(formatGrams(1, decimals: 1), '1,0');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:wsla/data.dart';

void main() {
  test('الإلغاء مسموح فقط قبل الإيفنت بـ ٤ أيام أو أكثر', () {
    final now = DateTime.now();
    expect(canCancelOn(now.add(const Duration(days: 5))), isTrue);
    expect(canCancelOn(now.add(const Duration(days: 4))), isTrue);
    expect(canCancelOn(now.add(const Duration(days: 3))), isFalse);
  });
}

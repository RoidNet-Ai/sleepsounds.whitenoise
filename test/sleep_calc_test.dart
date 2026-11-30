import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sounds/features/sleep/sleep_calc.dart';

void main() {
  test('clock wraps and latency counted once', () {
    expect(bedtime(7 * 60, 5, 15), 23 * 60 + 15);
    expect(wakeTime(23 * 60 + 15, 5, 15), 7 * 60);
    expect(clockText(shiftClock(0, -15)), '23:45');
  });
  test('CDC age boundaries', () {
    expect(sleepHours(12), (9, 12));
    expect(sleepHours(13), (8, 10));
    expect(sleepHours(18), (7, null));
    expect(sleepHours(60), (7, null));
    expect(sleepHours(61), (7, 9));
    expect(sleepHours(65), (7, 8));
  });
}

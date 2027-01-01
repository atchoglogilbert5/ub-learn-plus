import 'package:flutter_test/flutter_test.dart';
import 'package:ub_learn_plus/ai_usage.dart';
void main() {
  test('request estimate requires a newer sample in the same quota window', () {
    final at = DateTime(2027, 1, 2), reset = at.add(const Duration(hours: 4));
    PlanUse sample(int p, DateTime seen, DateTime end) =>
      (hours: (percent: p, resets: end), week: null, at: seen);
    final before = sample(48, at, reset);
    expect(requestUsage(before, sample(50, at.add(const Duration(seconds: 1)), reset)).hours, 2);
    expect(requestUsage(before, sample(50, at, reset)).hours, isNull);
    expect(requestUsage(before, sample(1, at.add(const Duration(seconds: 1)), reset.add(const Duration(hours: 5)))).hours, isNull);
    expect(requestUsage(null, null).label, 'N/A');
    expect(const RequestUsage(hours: 0, week: 0, local: true).description, contains('Local model'));
  });
}

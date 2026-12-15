import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/features/mascot/mood.dart';

void main() {
  final today = DateTime(2026, 12, 31);

  MascotMood mood({
    int daily = 0,
    int monthly = 0,
    String last = '2026-12-30',
    int dailyLimit = 200000,
    int monthlyLimit = 5000000,
    DateTime? now,
  }) => MascotMoodEngine.evaluate(
    todayTotal: daily,
    monthTotal: monthly,
    dailyBudgetLimit: dailyLimit,
    monthlyBudgetLimit: monthlyLimit,
    today: now ?? today,
    lastOpenedDate: last,
  );

  test('vượt hạn mức tháng ưu tiên hơn hạn mức ngày và lần mở đầu', () {
    expect(mood(daily: 200001, monthly: 5000001), MascotMood.sickDirtyMonthly);
    expect(
      mood(monthly: 5000001, last: '2026-12-31'),
      MascotMood.sickDirtyMonthly,
    );
  });

  test('vượt hạn mức ngày ưu tiên hơn lời chào', () {
    expect(mood(daily: 200001, monthly: 5000000), MascotMood.panicDaily);
  });

  test('lần mở đầu trong ngưỡng luôn được chào, kể cả bằng hạn mức', () {
    expect(mood(daily: 200000, monthly: 5000000), MascotMood.happyWelcome);
  });

  test('lần tiếp theo trong ngưỡng là an tâm', () {
    expect(
      mood(daily: 200000, monthly: 5000000, last: '2026-12-31'),
      MascotMood.calmGood,
    );
  });

  test('hạn mức 0 vô hiệu biểu cảm vượt ngưỡng tương ứng', () {
    expect(
      mood(
        daily: 900000,
        monthly: 9000000,
        dailyLimit: 0,
        monthlyLimit: 0,
        last: '2026-12-31',
      ),
      MascotMood.calmGood,
    );
    expect(
      mood(daily: 200001, monthly: 9000000, monthlyLimit: 0),
      MascotMood.panicDaily,
    );
  });

  test('Cún khỏe khi sang năm và bắt đầu tháng mới', () {
    expect(mood(daily: 100000, monthly: 6600000), MascotMood.sickDirtyMonthly);
    final january = DateTime(2027, 1, 1);
    expect(mood(now: january, last: '2026-12-31'), MascotMood.happyWelcome);
    expect(mood(now: january, last: '2027-01-01'), MascotMood.calmGood);
  });
}

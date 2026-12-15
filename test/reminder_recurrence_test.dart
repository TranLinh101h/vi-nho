import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/core/data/database.dart';
import 'package:so_cun/features/reminders/recurrence.dart';

Reminder schedule(DateTime start, RepeatType type) => Reminder(
  id: 5,
  title: 'Nhắc thử',
  scheduledAt: start,
  repeatType: type.name,
  isEnabled: true,
  isSpecialDay: false,
);

void main() {
  test('lặp theo tuần và không nhắc trước ngày đã chọn', () {
    final anchor = DateTime(2026, 12, 14, 19);
    final reminder = schedule(anchor, RepeatType.weekly);
    final now = DateTime(2026, 12, 2);
    expect(nextReminderOnOrAfter(reminder, now), anchor);
    expect(hasEarlierMatchingDate(reminder, now, anchor), isTrue);
    expect(
      hasEarlierMatchingDate(reminder, DateTime(2026, 12, 8), anchor),
      isFalse,
    );
    expect(reminderOccursOn(reminder, DateTime(2026, 12, 7)), isFalse);
    expect(reminderOccursOn(reminder, DateTime(2026, 12, 21)), isTrue);
  });

  test('hằng tháng bỏ qua tháng không có ngày đã chọn', () {
    final reminder = schedule(DateTime(2026, 1, 31, 9), RepeatType.monthly);
    expect(
      nextReminderOnOrAfter(reminder, DateTime(2026, 2, 1)),
      DateTime(2026, 3, 31, 9),
    );
    expect(reminderOccursOn(reminder, DateTime(2026, 2, 28)), isFalse);
  });

  test('hằng năm hỗ trợ ngày 29/02', () {
    final reminder = schedule(DateTime(2024, 2, 29, 9), RepeatType.yearly);
    expect(
      nextReminderOnOrAfter(reminder, DateTime(2026)),
      DateTime(2028, 2, 29, 9),
    );
    expect(reminderOccursOn(reminder, DateTime(2027, 2, 28)), isFalse);
  });

  test('nhắc một lần trong quá khứ không được lên lịch lại', () {
    final reminder = schedule(DateTime(2026, 12, 1, 9), RepeatType.none);
    expect(nextReminderOnOrAfter(reminder, DateTime(2026, 12, 2)), isNull);
  });
}

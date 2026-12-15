import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/features/reminders/lunar.dart';

void main() {
  // Gregorian dates published in the 2026 and 2027 Vietnamese year calendars:
  // https://amlichvn.net/lich-van-nien/2026/
  // https://amlichvn.net/lich-van-nien/2027/
  final testYears = [
    (
      2026,
      DateTime(2026, 2, 17),
      [
        '2026-03-03',
        '2026-04-02',
        '2026-05-01',
        '2026-05-31',
        '2026-06-29',
        '2026-07-28',
        '2026-08-27',
        '2026-09-25',
        '2026-10-24',
        '2026-11-23',
        '2026-12-23',
        '2027-01-22',
      ],
    ),
    (
      2027,
      DateTime(2027, 2, 6),
      [
        '2027-02-20',
        '2027-03-22',
        '2027-04-21',
        '2027-05-20',
        '2027-06-19',
        '2027-07-18',
        '2027-08-16',
        '2027-09-15',
        '2027-10-14',
        '2027-11-12',
        '2027-12-12',
        '2028-01-11',
      ],
    ),
  ];
  for (final (year, tet, moons) in testYears) {
    test('Tết $year và hai ngày liền kề', () {
      expect(VietnameseLunarCalendar.fromSolar(tet), (
        day: 1,
        month: 1,
        year: year,
        leap: false,
      ));
      expect(VietnameseLunarCalendar.eventsOn(tet), contains(SpecialDay.tet));
      expect(
        VietnameseLunarCalendar.isTet(tet.subtract(const Duration(days: 1))),
        isFalse,
      );
      expect(
        VietnameseLunarCalendar.isTet(tet.add(const Duration(days: 1))),
        isFalse,
      );
    });
    for (final (index, value) in moons.indexed) {
      test('Rằm tháng ${index + 1} năm $year ($value)', () {
        final date = DateTime.parse(value);
        expect(VietnameseLunarCalendar.fromSolar(date), (
          day: 15,
          month: index + 1,
          year: year,
          leap: false,
        ));
        expect(VietnameseLunarCalendar.isFullMoon(date), isTrue);
        expect(
          VietnameseLunarCalendar.isFullMoon(
            date.subtract(const Duration(days: 1)),
          ),
          isFalse,
        );
      });
    }
  }
  test('Rằm tháng Sáu nhuận 2025 và Giáng sinh dương lịch', () {
    final lunar = VietnameseLunarCalendar.fromSolar(DateTime(2025, 8, 8));
    expect(lunar, (day: 15, month: 6, year: 2025, leap: true));
    expect(
      VietnameseLunarCalendar.eventsOn(DateTime(2026, 12, 25)),
      contains(SpecialDay.christmas),
    );
  });
}

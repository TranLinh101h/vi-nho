import '../../l10n/localization.dart';
import 'package:vnlunar/vnlunar.dart';

typedef LunarDate = ({int day, int month, int year, bool leap});

abstract final class VietnameseLunarCalendar {
  static const timezoneName = 'Asia/Ho_Chi_Minh';
  static const utcOffset = 7;

  static LunarDate fromSolar(DateTime date) {
    final [day, month, year, leap] = convertSolar2Lunar(
      date.day,
      date.month,
      date.year,
      utcOffset,
    );
    return (day: day, month: month, year: year, leap: leap == 1);
  }

  static bool isFullMoon(DateTime date) => fromSolar(date).day == 15;

  static bool isTet(DateTime date) {
    final lunar = fromSolar(date);
    return lunar.day == 1 && lunar.month == 1 && !lunar.leap;
  }

  static List<SpecialDay> eventsOn(DateTime date) {
    final lunar = fromSolar(date);
    return [
      if (lunar.day == 15) SpecialDay.fullMoon,
      if (lunar.day == 1 && lunar.month == 1 && !lunar.leap) SpecialDay.tet,
      if (date.month == 12 && date.day == 25) SpecialDay.christmas,
    ];
  }
}

enum SpecialDay {
  fullMoon('lunar_full_moon'),
  christmas('christmas'),
  tet('tet');

  const SpecialDay(this.id);
  final String id;

  String label(AppLocalizations strings) => switch (this) {
    fullMoon => strings.fullMoon,
    christmas => strings.christmas,
    tet => strings.tet,
  };

  String subtitle(AppLocalizations strings) => switch (this) {
    fullMoon => strings.fullMoonSchedule,
    christmas => strings.christmasSchedule,
    tet => strings.tetSchedule,
  };

  DateTime? nextOnOrAfter(DateTime start) {
    for (var offset = 0; offset < 370; offset++) {
      final date = DateTime(start.year, start.month, start.day + offset);
      if (VietnameseLunarCalendar.eventsOn(date).contains(this)) return date;
    }
    return null;
  }
}

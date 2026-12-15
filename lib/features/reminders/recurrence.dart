import '../../l10n/localization.dart';
import '../../core/data/database.dart';

enum RepeatType {
  none,
  weekly,
  monthly,
  yearly;

  String label(AppLocalizations strings) => switch (this) {
    none => strings.repeatNone,
    weekly => strings.repeatWeekly,
    monthly => strings.repeatMonthly,
    yearly => strings.repeatYearly,
  };

  static RepeatType of(String value) =>
      values.firstWhere((type) => type.name == value, orElse: () => none);
}

DateTime? nextReminderOnOrAfter(Reminder reminder, DateTime start) {
  final anchor = reminder.scheduledAt.toLocal();
  if (!anchor.isBefore(start)) return anchor;
  return _matchingDate(RepeatType.of(reminder.repeatType), anchor, start);
}

DateTime? _matchingDate(RepeatType repeat, DateTime anchor, DateTime start) {
  DateTime at(int year, int month, int day) =>
      DateTime(year, month, day, anchor.hour, anchor.minute);

  switch (repeat) {
    case RepeatType.none:
      return null;
    case RepeatType.weekly:
      final offset = (anchor.weekday - start.weekday) % 7;
      final candidate = at(start.year, start.month, start.day + offset);
      return candidate.isBefore(start)
          ? at(candidate.year, candidate.month, candidate.day + 7)
          : candidate;
    case RepeatType.monthly:
      for (var offset = 0; offset < 3; offset++) {
        final month = at(start.year, start.month + offset, 1);
        final candidate = at(month.year, month.month, anchor.day);
        if (candidate.month == month.month && !candidate.isBefore(start)) {
          return candidate;
        }
      }
    case RepeatType.yearly:
      for (var offset = 0; offset <= 8; offset++) {
        final candidate = at(start.year + offset, anchor.month, anchor.day);
        if (candidate.month == anchor.month && !candidate.isBefore(start)) {
          return candidate;
        }
      }
  }
  return null;
}

bool reminderOccursOn(Reminder reminder, DateTime date) {
  final start = DateTime(date.year, date.month, date.day);
  final next = nextReminderOnOrAfter(reminder, start);
  return next != null &&
      next.isBefore(DateTime(date.year, date.month, date.day + 1));
}

bool hasEarlierMatchingDate(Reminder reminder, DateTime start, DateTime first) {
  final match = _matchingDate(RepeatType.of(reminder.repeatType), first, start);
  return match != null && match.isBefore(first);
}

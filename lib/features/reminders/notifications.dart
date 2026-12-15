import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/data/database.dart';
import '../../l10n/localization.dart';
import 'lunar.dart';
import 'recurrence.dart';

typedef _Schedule = ({
  int id,
  String title,
  String body,
  tz.TZDateTime when,
  DateTimeComponents? repeat,
});

class SoCunNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;
  List<_Schedule> _last = [];
  AndroidScheduleMode? _lastMode;
  DateTime? _lastDay;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> initialize() => _initialization ??= _initialize().onError((
    Object error,
    StackTrace stack,
  ) {
    _initialization = null;
    Error.throwWithStackTrace(error, stack);
  });

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
  }

  Future<bool> requestPermission() async {
    await initialize();
    if (await _android?.areNotificationsEnabled() == true) return true;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  Future<void> sync(
    AppSetting settings,
    List<Reminder> reminders, {
    bool force = false,
  }) async {
    await initialize();
    if (await _android?.areNotificationsEnabled() != true) {
      _lastMode = null;
      return;
    }
    final strings = walletStrings(settings.localeCode);
    final channel = AndroidNotificationChannel(
      'so_cun_reminders',
      strings.reminders,
      description: strings.channelDescription,
    );
    await _android?.createNotificationChannel(channel);
    final zone = await _localZone();
    final now = tz.TZDateTime.now(zone);
    final today = DateTime(now.year, now.month, now.day);
    final mode = await _android?.canScheduleExactNotifications() == true
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final desired = <_Schedule>[];
    if (settings.dailyReminderEnabled) {
      final hour = settings.dailyReminderHour;
      final minute = settings.dailyReminderMinute;
      var when = tz.TZDateTime(
        zone,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (!when.isAfter(now)) {
        when = tz.TZDateTime(
          zone,
          now.year,
          now.month,
          now.day + 1,
          hour,
          minute,
        );
      }
      final time =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      desired.add((
        id: 1,
        title: walletName(settings.bookName, strings),
        body: strings.alertTime(time),
        when: when,
        repeat: DateTimeComponents.time,
      ));
    }
    for (final reminder in reminders.where(
      (item) => item.isEnabled && !item.isSpecialDay,
    )) {
      final civilNow = DateTime(
        now.year,
        now.month,
        now.day,
        now.hour,
        now.minute,
        now.second,
        now.millisecond,
      );
      final next = nextReminderOnOrAfter(reminder, civilNow);
      if (next == null) continue;
      tz.TZDateTime at(DateTime date) => tz.TZDateTime(
        zone,
        date.year,
        date.month,
        date.day,
        date.hour,
        date.minute,
      );
      final repeat = switch (RepeatType.of(reminder.repeatType)) {
        RepeatType.none => null,
        RepeatType.weekly => DateTimeComponents.dayOfWeekAndTime,
        RepeatType.monthly => DateTimeComponents.dayOfMonthAndTime,
        RepeatType.yearly => DateTimeComponents.dateAndTime,
      };
      final id = reminder.id + 100;
      if (repeat == null || !hasEarlierMatchingDate(reminder, civilNow, next)) {
        desired.add((
          id: id,
          title: reminder.title,
          body: strings.personalAlert,
          when: at(next),
          repeat: repeat,
        ));
        continue;
      }

      // Android component matching ignores the first eligible date. Keep these
      // occurrences one-off until the first eligible date is the next match.
      var occurrence = next;
      for (var index = 0; index < 16; index++) {
        desired.add((
          id: -id * 16 - index,
          title: reminder.title,
          body: strings.personalAlert,
          when: at(occurrence),
          repeat: null,
        ));
        final following = nextReminderOnOrAfter(
          reminder,
          occurrence.add(const Duration(minutes: 1)),
        );
        if (following == null) break;
        occurrence = following;
      }
    }

    final vietnam = tz.getLocation(VietnameseLunarCalendar.timezoneName);
    final vietnamNow = tz.TZDateTime.now(vietnam);
    final specialDays = reminders
        .where((item) => item.isEnabled && item.isSpecialDay)
        .map((item) => item.specialType)
        .toSet();
    if (specialDays.isNotEmpty) {
      for (var offset = 0; offset < 1462; offset++) {
        final date = DateTime(
          vietnamNow.year,
          vietnamNow.month,
          vietnamNow.day + offset,
        );
        for (final event in VietnameseLunarCalendar.eventsOn(date)) {
          if (!specialDays.contains(event.id)) continue;
          final fullMoon = event == SpecialDay.fullMoon;
          final alert = tz.TZDateTime(
            vietnam,
            date.year,
            date.month,
            date.day - (fullMoon ? 1 : 0),
            fullMoon ? 19 : 8,
          );
          if (!alert.isAfter(vietnamNow)) continue;
          desired.add((
            id:
                100000000 +
                date.year * 10000 +
                date.month * 100 +
                date.day +
                event.index * 100000000,
            title: event.label(strings),
            body: fullMoon ? strings.fullMoonAlert : strings.holidayAlert,
            when: alert,
            repeat: null,
          ));
        }
      }
    }

    if (!force &&
        _lastMode == mode &&
        _lastDay == today &&
        _last.length == desired.length &&
        Iterable<int>.generate(
          desired.length,
        ).every((i) => _last[i] == desired[i])) {
      return;
    }

    final pending = {
      for (final item in await _plugin.pendingNotificationRequests())
        item.id: item,
    };
    final previous = {for (final item in _last) item.id: item};
    final expected = desired.map((item) => item.id).toSet();
    for (final id in pending.keys.where((id) => !expected.contains(id))) {
      await _plugin.cancel(id: id);
    }
    for (final item in desired) {
      if (!force &&
          _lastMode == mode &&
          pending.containsKey(item.id) &&
          previous[item.id] == item) {
        continue;
      }
      await _schedule(item, mode, channel);
    }
    _last = desired;
    _lastMode = mode;
    _lastDay = today;
  }

  Future<tz.Location> _localZone() async {
    try {
      return tz.getLocation(
        (await FlutterTimezone.getLocalTimezone()).identifier,
      );
    } catch (_) {
      return tz.getLocation(VietnameseLunarCalendar.timezoneName);
    }
  }

  Future<void> _schedule(
    _Schedule item,
    AndroidScheduleMode mode,
    AndroidNotificationChannel channel,
  ) async {
    Future<void> schedule(AndroidScheduleMode scheduleMode) =>
        _plugin.zonedSchedule(
          id: item.id,
          title: item.title,
          body: item.body,
          scheduledDate: item.when,
          matchDateTimeComponents: item.repeat,
          androidScheduleMode: scheduleMode,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
            ),
          ),
        );
    try {
      await schedule(mode);
    } on PlatformException catch (error) {
      if (mode != AndroidScheduleMode.exactAllowWhileIdle ||
          error.code != 'exact_alarms_not_permitted') {
        rethrow;
      }
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }
}

import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../../core/data/database.dart';
import '../../core/format.dart';
import '../../l10n/localization.dart';
import '../mascot/zodiac_theme.dart';

abstract final class AndroidSpendingWidget {
  static const name = 'com.tlmobile.socun.SoCunWidgetProvider';

  static Future<void> sync(AppSetting settings, List<Expense> expenses) async {
    final days = <String, int>{};
    final months = <String, int>{};
    final today = dateKey(DateTime.now());
    final currentMonth = today.substring(0, 7);
    for (final expense in expenses) {
      final key = expense.date;
      if (key.length != 10) continue;
      final month = key.substring(0, 7);
      if (month.compareTo(currentMonth) < 0) continue;
      if (key.compareTo(today) >= 0) {
        days.update(
          key,
          (value) => value + expense.amount,
          ifAbsent: () => expense.amount,
        );
      }
      months.update(
        month,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final strings = walletStrings(settings.localeCode);
    final zodiac = ZodiacThemeRegistry.byId(settings.zodiacId);
    await HomeWidget.saveWidgetData(
      'spending',
      jsonEncode({
        'daily': settings.dailyBudgetLimit,
        'title': walletName(settings.bookName, strings),
        'locale': strings.localeName,
        'zodiac': zodiac.id.name,
        'surface': zodiac.surface.toARGB32(),
        'accent': zodiac.primary.toARGB32(),
        'empty': strings.widgetEmpty,
        'urgent': strings.widgetUrgent,
        'unlimited': strings.unlimited,
        'add': strings.widgetAdd,
        'addDescription': strings.addExpense,
        'reminderEnabled': settings.dailyReminderEnabled,
        'reminderHour': settings.dailyReminderHour,
        'reminderMinute': settings.dailyReminderMinute,
        'monthly': settings.monthlyBudgetLimit,
        'lastOpened': settings.lastOpenedDate,
        'days': days,
        'months': months,
      }),
    );
    await HomeWidget.updateWidget(qualifiedAndroidName: name);
  }

  static bool isAddLink(Uri? uri) =>
      uri?.scheme == 'socun' && uri?.host == 'expense' && uri?.path == '/add';
}

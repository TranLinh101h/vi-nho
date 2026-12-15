import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database.dart';

final databaseProvider = Provider<SoCunDatabase>((ref) {
  final database = SoCunDatabase();
  ref.onDispose(database.close);
  return database;
});

final expensesProvider = StreamProvider<List<Expense>>(
  (ref) => ref.watch(databaseProvider).watchExpenses(),
);
final settingsProvider = StreamProvider<AppSetting>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);
final remindersProvider = StreamProvider<List<Reminder>>(
  (ref) => ref.watch(databaseProvider).watchReminders(),
);

final todayProvider = NotifierProvider<TodayClock, DateTime>(TodayClock.new);

class TodayClock extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  void refresh() {
    final now = DateTime.now();
    if (now.year != state.year ||
        now.month != state.month ||
        now.day != state.day) {
      state = now;
    }
  }
}

final welcomeProvider = NotifierProvider<WelcomeDay, String?>(WelcomeDay.new);

class WelcomeDay extends Notifier<String?> {
  @override
  String? build() => null;
  void setDay(String? value) => state = value;
}

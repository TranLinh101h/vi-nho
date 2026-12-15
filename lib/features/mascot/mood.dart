import '../../core/format.dart';

enum MascotMood { sickDirtyMonthly, panicDaily, happyWelcome, calmGood }

abstract final class MascotMoodEngine {
  static MascotMood evaluate({
    required int todayTotal,
    required int monthTotal,
    required int dailyBudgetLimit,
    required int monthlyBudgetLimit,
    required DateTime today,
    required String lastOpenedDate,
  }) {
    if (monthlyBudgetLimit > 0 && monthTotal > monthlyBudgetLimit) {
      return MascotMood.sickDirtyMonthly;
    }
    if (dailyBudgetLimit > 0 && todayTotal > dailyBudgetLimit) {
      return MascotMood.panicDaily;
    }
    return lastOpenedDate != dateKey(today)
        ? MascotMood.happyWelcome
        : MascotMood.calmGood;
  }
}

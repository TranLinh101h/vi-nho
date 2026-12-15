import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/core/data/database.dart';

void main() {
  test('mở lại SQLite giữ đúng một bản cài đặt và giữ dữ liệu', () async {
    final folder = await Directory.systemTemp.createTemp('so-cun-db-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/socun.sqlite');
    final first = SoCunDatabase(NativeDatabase(file));
    try {
      expect((await first.settings()).dailyBudgetLimit, 200000);
      await first.saveSettings(
        const AppSettingsCompanion(
          dailyBudgetLimit: Value(180000),
          hasTippedSupporter: Value(true),
        ),
      );
      await first.saveExpense(
        ExpensesCompanion.insert(
          amount: 65000,
          categoryId: 'food',
          date: '2026-12-05',
          createdAt: DateTime(2026, 12, 5, 13),
        ),
      );
      await first
          .into(first.appSettings)
          .insert(const AppSettingsCompanion(id: Value(2)));
    } finally {
      await first.close();
    }

    for (var i = 0; i < 2; i++) {
      final reopened = SoCunDatabase(NativeDatabase(file));
      try {
        final settings = await reopened.watchSettings().first;
        expect(settings.dailyBudgetLimit, 180000);
        expect(settings.hasTippedSupporter, isTrue);
        expect(await reopened.select(reopened.appSettings).get(), hasLength(1));
        expect((await reopened.watchExpenses().first).single.amount, 65000);
        expect(await reopened.watchReminders().first, hasLength(3));
      } finally {
        await reopened.close();
      }
    }
  });
}

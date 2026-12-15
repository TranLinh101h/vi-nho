import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../format.dart';
import '../../l10n/localization.dart';

part 'database.g.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer().customConstraint(
    'NOT NULL CHECK (amount BETWEEN 1 AND $maxAmount)',
  )();
  TextColumn get categoryId => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get date => text()();
  TextColumn get receiptImagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get scheduledAt => dateTime().named('date_time')();
  TextColumn get repeatType => text().withDefault(const Constant('none'))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isSpecialDay => boolean().withDefault(const Constant(false))();
  TextColumn get specialType => text().unique().nullable()();
}

class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get dailyBudgetLimit =>
      integer().withDefault(const Constant(200000))();
  IntColumn get monthlyBudgetLimit =>
      integer().withDefault(const Constant(5000000))();
  BoolColumn get dailyReminderEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get dailyReminderHour =>
      integer().withDefault(const Constant(19))();
  IntColumn get dailyReminderMinute =>
      integer().withDefault(const Constant(0))();
  TextColumn get lastOpenedDate => text().withDefault(const Constant(''))();
  BoolColumn get hasTippedSupporter =>
      boolean().withDefault(const Constant(false))();
  TextColumn get zodiacId => text().withDefault(const Constant('dog'))();
  TextColumn get bookName => text().nullable()();
  TextColumn get localeCode => text().withDefault(const Constant('vi'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Expenses, Reminders, AppSettings])
class SoCunDatabase extends _$SoCunDatabase {
  SoCunDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'so_cun'));
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await transaction(() async {
          await migrator.addColumn(appSettings, appSettings.zodiacId);
          await migrator.addColumn(appSettings, appSettings.bookName);
          await migrator.addColumn(appSettings, appSettings.localeCode);
        });
      }
    },
    beforeOpen: (_) => transaction(() async {
      // SQLite assigns a new rowid when an INTEGER PRIMARY KEY is omitted.
      await into(appSettings).insert(
        const AppSettingsCompanion(id: Value(1)),
        mode: InsertMode.insertOrIgnore,
      );
      await (delete(appSettings)..where((row) => row.id.equals(1).not())).go();
      final strings = walletStrings('vi');
      for (final entry in {
        'lunar_full_moon': strings.fullMoon,
        'christmas': strings.christmas,
        'tet': strings.tet,
      }.entries) {
        await into(reminders).insert(
          RemindersCompanion.insert(
            title: entry.value,
            scheduledAt: DateTime(2000),
            isEnabled: const Value(false),
            isSpecialDay: const Value(true),
            specialType: Value(entry.key),
            repeatType: Value(
              entry.key == 'lunar_full_moon' ? 'monthly' : 'yearly',
            ),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    }),
  );

  Stream<List<Expense>> watchExpenses() =>
      (select(expenses)..orderBy([
            (row) => OrderingTerm.desc(row.date),
            (row) => OrderingTerm.desc(row.createdAt),
            (row) => OrderingTerm.desc(row.id),
          ]))
          .watch();
  Stream<List<Reminder>> watchReminders() => (select(
    reminders,
  )..orderBy([(row) => OrderingTerm.asc(row.scheduledAt)])).watch();
  Selectable<AppSetting> get _settingsRow =>
      select(appSettings)..where((row) => row.id.equals(1));

  Stream<AppSetting> watchSettings() => _settingsRow.watchSingle();
  Future<AppSetting> settings() => _settingsRow.getSingle();

  Future<void> saveSettings(AppSettingsCompanion changes) async {
    await (update(
      appSettings,
    )..where((row) => row.id.equals(1))).write(changes);
  }

  Future<void> saveExpense(ExpensesCompanion values, {int? id}) async {
    if (id == null) {
      await into(expenses).insert(values);
    } else {
      await (update(expenses)..where((row) => row.id.equals(id))).write(values);
    }
  }

  Future<void> removeExpense(int id) async {
    await (delete(expenses)..where((row) => row.id.equals(id))).go();
  }

  Future<void> saveReminder(RemindersCompanion values, {int? id}) async {
    if (id == null) {
      await into(reminders).insert(values);
    } else {
      await (update(
        reminders,
      )..where((row) => row.id.equals(id))).write(values);
    }
  }

  Future<void> removeReminder(int id) async {
    await (delete(reminders)..where((row) => row.id.equals(id))).go();
  }
}

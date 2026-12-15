import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:path/path.dart' as p;

import '../../core/categories.dart';
import '../../core/data/database.dart';
import '../../core/format.dart';
import '../../l10n/localization.dart';
import '../mascot/zodiac_theme.dart';
import '../receipts/receipt_files.dart';
import '../reminders/lunar.dart';
import '../reminders/recurrence.dart';

class SoCunBackup {
  const SoCunBackup(this.db);
  final SoCunDatabase db;
  static const maxBackupBytes = 128 * 1024 * 1024;

  Future<Uint8List> export() => db.transaction(() async {
    final config = await db.settings();
    final expenses = await db.select(db.expenses).get();
    final reminders = await db.select(db.reminders).get();
    final records = <Map<String, Object?>>[];
    for (final expense in expenses) {
      final name = expense.receiptImagePath;
      final file = name == null ? null : await ReceiptFiles.resolve(name);
      final bytes = file != null && await file.exists()
          ? await file.readAsBytes()
          : null;
      records.add({
        'amount': expense.amount,
        'categoryId': expense.categoryId,
        'note': expense.note,
        'date': expense.date,
        'createdAt': expense.createdAt.toUtc().toIso8601String(),
        if (bytes != null) 'receipt': base64Encode(bytes),
        if (bytes != null) 'extension': p.extension(name!),
      });
    }
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'format': 'so-cun',
          'version': 1,
          'expenses': records,
          'reminders': [
            for (final item in reminders)
              {
                'title': item.title,
                'dateTime': item.scheduledAt.toUtc().toIso8601String(),
                'repeatType': item.repeatType,
                'isEnabled': item.isEnabled,
                'specialType': item.specialType,
              },
          ],
          'settings': {
            'dailyBudgetLimit': config.dailyBudgetLimit,
            'monthlyBudgetLimit': config.monthlyBudgetLimit,
            'dailyReminderEnabled': config.dailyReminderEnabled,
            'dailyReminderHour': config.dailyReminderHour,
            'dailyReminderMinute': config.dailyReminderMinute,
            'lastOpenedDate': config.lastOpenedDate,
            'hasTippedSupporter': config.hasTippedSupporter,
            'zodiacId': config.zodiacId,
            'bookName': config.bookName,
            'localeCode': config.localeCode,
          },
        }),
      ),
    );
  });

  Future<void> restore(File file) async {
    if (await file.length() > maxBackupBytes) {
      throw const FormatException('Tệp vượt quá 128 MB');
    }
    final root = _map(jsonDecode(await file.readAsString()));
    if (root['format'] != 'so-cun' || root['version'] != 1) {
      throw const FormatException('Tệp sao lưu không hợp lệ');
    }
    final config = _map(root['settings']);
    final lastOpened = _string(config['lastOpenedDate'], 10);
    if (lastOpened.isNotEmpty && parseDateKey(lastOpened) == null) {
      throw const FormatException('Ngày không hợp lệ');
    }
    final zodiacId = config.containsKey('zodiacId')
        ? _string(config['zodiacId'], 16)
        : null;
    final localeCode = config.containsKey('localeCode')
        ? _string(config['localeCode'], 2)
        : null;
    if ((zodiacId != null &&
            !ZodiacId.values.any((id) => id.name == zodiacId)) ||
        (localeCode != null && localeCode != 'vi' && localeCode != 'en')) {
      throw const FormatException('Invalid appearance preferences');
    }
    final settings = AppSettingsCompanion(
      dailyBudgetLimit: Value(
        _integer(config['dailyBudgetLimit'], 0, maxAmount),
      ),
      monthlyBudgetLimit: Value(
        _integer(config['monthlyBudgetLimit'], 0, maxAmount),
      ),
      dailyReminderEnabled: Value(_bool(config['dailyReminderEnabled'])),
      dailyReminderHour: Value(_integer(config['dailyReminderHour'], 0, 23)),
      dailyReminderMinute: Value(
        _integer(config['dailyReminderMinute'], 0, 59),
      ),
      hasTippedSupporter: Value(_bool(config['hasTippedSupporter'])),
      lastOpenedDate: Value(lastOpened),
      zodiacId: zodiacId == null ? const Value.absent() : Value(zodiacId),
      bookName: config.containsKey('bookName')
          ? Value(_bookName(config['bookName']))
          : const Value.absent(),
      localeCode: localeCode == null ? const Value.absent() : Value(localeCode),
    );
    final reminderValues = <RemindersCompanion>[];
    final seen = <String>{};
    for (final raw in _list(root['reminders'])) {
      final reminder = _map(raw);
      final title = _string(reminder['title'], 120).trim();
      final repeat = _string(reminder['repeatType'], 20);
      final specialType = reminder['specialType'];
      if (title.isEmpty ||
          !RepeatType.values.any((type) => type.name == repeat) ||
          (specialType != null &&
              (specialType is! String ||
                  !SpecialDay.values.any((day) => day.id == specialType) ||
                  !seen.add(specialType)))) {
        throw const FormatException('Nhắc nhở không hợp lệ');
      }
      reminderValues.add(
        RemindersCompanion.insert(
          title: title,
          scheduledAt: _dateTime(reminder['dateTime']),
          repeatType: Value(repeat),
          isSpecialDay: Value(specialType != null),
          specialType: Value(specialType as String?),
          isEnabled: Value(_bool(reminder['isEnabled'])),
        ),
      );
    }
    for (final day in SpecialDay.values.where(
      (day) => !seen.contains(day.id),
    )) {
      reminderValues.add(
        RemindersCompanion.insert(
          title: day.label(walletStrings(localeCode)),
          scheduledAt: DateTime(2000),
          specialType: Value(day.id),
          isSpecialDay: const Value(true),
          isEnabled: const Value(false),
          repeatType: Value(day == SpecialDay.fullMoon ? 'monthly' : 'yearly'),
        ),
      );
    }
    final newImages = <String>[];
    late List<String?> oldImages;
    try {
      final expenseValues = <ExpensesCompanion>[];
      for (final raw in _list(root['expenses'])) {
        final expense = _map(raw);
        final amount = _integer(expense['amount'], 1, maxAmount);
        final date = _string(expense['date'], 10);
        final category = _string(expense['categoryId'], 20);
        final note = _string(expense['note'], 250);
        final created = _dateTime(expense['createdAt']);
        final day = parseDateKey(date);
        if (day == null ||
            day.year < 1900 ||
            day.year > 2200 ||
            !Category.values.any((item) => item.name == category)) {
          throw const FormatException('Khoản chi không hợp lệ');
        }
        String? name;
        if (expense['receipt'] case final String receipt) {
          final bytes = base64Decode(receipt);
          name = await ReceiptFiles.persist(
            bytes,
            _string(expense['extension'], 9),
          );
          newImages.add(name);
        } else if (expense['receipt'] != null) {
          throw const FormatException('Ảnh hóa đơn không hợp lệ');
        }
        expenseValues.add(
          ExpensesCompanion.insert(
            amount: amount,
            categoryId: category,
            note: Value(note),
            date: date,
            createdAt: created,
            receiptImagePath: Value(name),
          ),
        );
      }
      await db.transaction(() async {
        oldImages = (await db.select(db.expenses).get())
            .map((item) => item.receiptImagePath)
            .toList();
        // Keep Android reminder IDs monotonic so restored schedules can't reuse stale IDs.
        await db.delete(db.expenses).go();
        await db.delete(db.reminders).go();
        await db.batch((batch) {
          batch.insertAll(db.expenses, expenseValues);
          batch.insertAll(db.reminders, reminderValues);
        });
        final current = await db.settings();
        await db.saveSettings(
          settings.copyWith(
            hasTippedSupporter: Value(
              current.hasTippedSupporter || settings.hasTippedSupporter.value,
            ),
          ),
        );
      });
    } catch (_) {
      for (final image in newImages) {
        await ReceiptFiles.remove(image);
      }
      rethrow;
    }
    for (final image in oldImages) {
      await ReceiptFiles.remove(image);
    }
  }

  Map<String, dynamic> _map(Object? item) {
    if (item is Map<String, dynamic>) return item;
    throw const FormatException('Dữ liệu không hợp lệ');
  }

  List<dynamic> _list(Object? item) {
    if (item is List<dynamic>) return item;
    throw const FormatException('Danh sách không hợp lệ');
  }

  String _string(Object? value, int maximum) {
    if (value is String && value.length <= maximum) return value;
    throw const FormatException('Văn bản không hợp lệ');
  }

  String? _bookName(Object? value) {
    if (value == null) return null;
    if (value is! String || value.characters.length > maxWalletNameLength) {
      throw const FormatException('Invalid wallet name');
    }
    final name = value.trim();
    return name.isEmpty ? null : name;
  }

  int _integer(Object? value, int minimum, int maximum) {
    if (value is int && value >= minimum && value <= maximum) return value;
    throw const FormatException('Số không hợp lệ');
  }

  bool _bool(Object? value) {
    if (value is bool) return value;
    throw const FormatException('Tùy chọn không hợp lệ');
  }

  DateTime _dateTime(Object? value) {
    final date = value is String ? DateTime.tryParse(value) : null;
    if (date == null || date.year < 1900 || date.year > 2201) {
      throw const FormatException('Thời điểm không hợp lệ');
    }
    return date;
  }
}

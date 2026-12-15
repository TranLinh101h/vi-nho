import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:so_cun/app/design.dart';
import 'package:so_cun/app/so_cun_app.dart';
import 'package:so_cun/core/categories.dart';
import 'package:so_cun/core/data/database.dart';
import 'package:so_cun/core/data/providers.dart';
import 'package:so_cun/features/mascot/mood.dart';
import 'package:so_cun/features/mascot/zodiac_mascot.dart';
import 'package:so_cun/features/mascot/zodiac_theme.dart';
import 'package:so_cun/l10n/localization.dart';

double contrast(Color a, Color b) {
  final values = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (values.last + .05) / (values.first + .05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all 48 mascot expressions are included in the Android app assets',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      for (final zodiac in ZodiacThemeRegistry.all) {
        for (final mood in MascotMood.values) {
          expect(assets, contains(zodiac.imagePath(mood)));
        }
      }
    },
  );

  test('all 12 palettes meet AA and have four distinct lines per language', () {
    final zodiac = ZodiacThemeRegistry.all;
    expect(zodiac.map((item) => item.id).toSet(), ZodiacId.values.toSet());
    expect(zodiac.map((item) => item.primary).toSet(), hasLength(12));
    expect(zodiac.map((item) => item.motionPeriod).toSet(), hasLength(12));
    expect(ZodiacThemeRegistry.byId('unknown').id, ZodiacId.dog);
    for (final item in zodiac) {
      final colors = walletTheme(item).colorScheme;
      for (final pair in [
        (colors.onPrimary, colors.primary),
        (colors.onSurface, colors.surface),
        (colors.onSecondaryContainer, colors.secondaryContainer),
        (item.primary, item.surface),
        (item.primary, Colors.white),
        (ink, item.tint),
        (muted, item.surface),
      ]) {
        expect(
          contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(4.5),
          reason: item.id.name,
        );
      }
      for (final locale in const ['vi', 'en']) {
        final strings = walletStrings(locale);
        expect(item.name(strings), isNotEmpty);
        expect(
          MascotMood.values.map((mood) => item.dialogue(strings, mood)).toSet(),
          hasLength(4),
        );
      }
    }
    expect(ZodiacThemeRegistry.byId('cat').name(walletStrings('en')), 'Cat');
    expect(
      Category.values.map((c) => c.label(walletStrings('en'))).toSet(),
      hasLength(8),
    );
  });

  test(
    'opens the v1 schema, preserves legacy data, and persists new preferences',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'tinywallet-migration-',
      );
      final file = File('${directory.path}/so_cun.sqlite');
      addTearDown(() => directory.delete(recursive: true));

      final db = SoCunDatabase(
        NativeDatabase(
          file,
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE app_settings (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          daily_budget_limit INTEGER NOT NULL DEFAULT 200000,
          monthly_budget_limit INTEGER NOT NULL DEFAULT 5000000,
          daily_reminder_enabled INTEGER NOT NULL DEFAULT 1,
          daily_reminder_hour INTEGER NOT NULL DEFAULT 19,
          daily_reminder_minute INTEGER NOT NULL DEFAULT 0,
          last_opened_date TEXT NOT NULL DEFAULT '',
          has_tipped_supporter INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE expenses (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          amount INTEGER NOT NULL CHECK (amount BETWEEN 1 AND 999999999999),
          category_id TEXT NOT NULL,
          note TEXT NOT NULL DEFAULT '',
          date TEXT NOT NULL,
          receipt_image_path TEXT,
          created_at INTEGER NOT NULL
        );
        CREATE TABLE reminders (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          date_time INTEGER NOT NULL,
          repeat_type TEXT NOT NULL DEFAULT 'none',
          is_enabled INTEGER NOT NULL DEFAULT 1,
          is_special_day INTEGER NOT NULL DEFAULT 0,
          special_type TEXT UNIQUE
        );
        INSERT INTO app_settings VALUES (1, 150000, 6250000, 0, 20, 30, '2026-12-05', 1);
        INSERT INTO expenses VALUES (42, 65000, 'food', 'Lunch', '2026-12-05', 'photo.png', 1796454000);
        INSERT INTO reminders VALUES (73, 'Pay rent', 1796454000, 'monthly', 1, 0, NULL);
        PRAGMA user_version = 1;
      ''');
          },
        ),
      );
      try {
        final settings = await db.settings();
        expect(settings.zodiacId, 'dog');
        expect(settings.bookName, isNull);
        expect(settings.localeCode, 'vi');
        expect(settings.dailyBudgetLimit, 150000);
        expect(settings.monthlyBudgetLimit, 6250000);
        expect(settings.dailyReminderEnabled, isFalse);
        expect(settings.dailyReminderHour, 20);
        expect(settings.dailyReminderMinute, 30);
        expect(settings.lastOpenedDate, '2026-12-05');
        expect(settings.hasTippedSupporter, isTrue);
        final expense = (await db.select(db.expenses).get()).single;
        expect(expense.id, 42);
        expect(expense.receiptImagePath, 'photo.png');
        expect(expense.amount, 65000);
        final reminder = (await db.select(db.reminders).get()).singleWhere(
          (item) => item.id == 73,
        );
        expect(reminder.title, 'Pay rent');
        expect(reminder.repeatType, 'monthly');
        await db.saveSettings(
          const AppSettingsCompanion(
            zodiacId: Value('cat'),
            bookName: Value('Ví của Linh'),
            localeCode: Value('en'),
          ),
        );
      } finally {
        await db.close();
      }

      final reopened = SoCunDatabase(NativeDatabase(file));
      try {
        final settings = await reopened.settings();
        expect(settings.zodiacId, 'cat');
        expect(settings.bookName, 'Ví của Linh');
        expect(settings.localeCode, 'en');
        expect(settings.dailyBudgetLimit, 150000);
      } finally {
        await reopened.close();
      }
    },
  );

  testWidgets('one header action, live language, wallet name and zodiac', (
    tester,
  ) async {
    // Disable mascot motion for deterministic settling during the live test.
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    final db = SoCunDatabase(NativeDatabase.memory());
    final platform =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const notifications = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    platform.setMockMethodCallHandler(
      notifications,
      (call) async => call.method == 'initialize',
    );
    addTearDown(() => platform.setMockMethodCallHandler(notifications, null));
    const homeWidget = MethodChannel('home_widget');
    Map<String, dynamic>? widgetPayload;
    platform.setMockMethodCallHandler(homeWidget, (call) async {
      if (call.method == 'saveWidgetData') {
        final json = call.arguments['data'] as String;
        widgetPayload = jsonDecode(json) as Map<String, dynamic>;
      }
      return call.method == 'initiallyLaunchedFromHomeWidget' ? null : true;
    });
    addTearDown(() => platform.setMockMethodCallHandler(homeWidget, null));

    await tester.runAsync(() async {
      await db.saveSettings(
        const AppSettingsCompanion(dailyReminderEnabled: Value(false)),
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const SoCunApp(),
      ),
    );

    final header = find.byKey(const Key('wallet-header-name'));
    String name() => tester.widget<Text>(header).data!;
    final settings = find.byKey(const Key('open-settings'));
    final back = find.byKey(const Key('settings-back'));
    final settingsTitle = find.byKey(const Key('settings-page-title'));
    final preview = find.byKey(const Key('zodiac-preview-mascot'));
    String title() => tester.widget<Text>(settingsTitle).data!;

    expect(
      tester
          .widget<AppBar>(find.byType(AppBar))
          .actions!
          .whereType<IconButton>(),
      hasLength(1),
    );
    expect(name(), 'Ví Nhỏ');

    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(title(), 'Cài đặt');
    expect(back, findsOneWidget);
    expect(header, findsNothing);
    expect(settings, findsNothing);

    final language = find.text('English');
    await tester.scrollUntilVisible(
      language.hitTestable(),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(language);
    await tester.pumpAndSettle();
    expect(title(), 'Settings');
    expect(find.text('Language'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    expect(widgetPayload?['title'], 'TinyWallet');
    expect(widgetPayload?['empty'], 'No expenses logged today!');

    final nameEntry = find.byKey(const Key('wallet-name-entry'));
    await tester.scrollUntilVisible(
      nameEntry.hitTestable(),
      -160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(nameEntry, '  Ví của Linh  ');
    await tester.pumpAndSettle();
    final saveName = find.byKey(const Key('save-wallet-name'));
    await tester.ensureVisible(saveName);
    await tester.tap(saveName);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 150));
    expect(widgetPayload?['title'], 'Ví của Linh');

    final appearance = find.byKey(const Key('choose-appearance'));
    await tester.ensureVisible(appearance);
    await tester.tap(appearance);
    await tester.pumpAndSettle();
    expect(title(), walletStrings('en').appearance);
    expect(back, findsOneWidget);
    expect(header, findsNothing);
    final cat = find.byKey(const ValueKey('zodiac-cat'));
    await tester.scrollUntilVisible(
      cat.hitTestable(),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(cat);
    await tester.pumpAndSettle();
    final avatar = tester.widget<ZodiacMascot>(preview);
    expect(avatar.zodiac.id, ZodiacId.cat);
    expect(
      Theme.of(tester.element(settingsTitle)).colorScheme.primary,
      avatar.zodiac.primary,
    );
    expect(find.text(walletStrings('en').catHappy), findsOneWidget);
    final calm = find.text(walletStrings('en').calm);
    await tester.scrollUntilVisible(
      calm.hitTestable(),
      -115,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(calm.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(walletStrings('en').catCalm), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    expect(widgetPayload?['locale'], 'en');
    expect(widgetPayload?['zodiac'], 'cat');
    expect(widgetPayload?['title'], 'Ví của Linh');
    expect(widgetPayload?['surface'], avatar.zodiac.surface.toARGB32());
    expect(widgetPayload?['accent'], avatar.zodiac.primary.toARGB32());

    for (final id in ZodiacId.values) {
      final animal = find.byKey(ValueKey('zodiac-${id.name}'));
      await tester.scrollUntilVisible(
        animal.hitTestable(),
        115,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(animal);
      await tester.pumpAndSettle();
      expect(tester.widget<ZodiacMascot>(preview).zodiac.id, id);
    }

    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(title(), 'Settings');

    final dataTitle = find.text(walletStrings('en').dataAndSupport);
    await tester.scrollUntilVisible(
      dataTitle.hitTestable(),
      170,
      scrollable: find.byType(Scrollable).first,
    );
    expect(dataTitle, findsOneWidget);
    expect(find.text(walletStrings('en').backups), findsOneWidget);
    expect(find.text(walletStrings('en').tipTitle), findsOneWidget);
    expect(back.hitTestable(), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(name(), 'Ví của Linh');
    expect(
      tester
          .widget<ZodiacMascot>(find.byKey(const Key('header-mascot')))
          .zodiac
          .id,
      ZodiacId.pig,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}

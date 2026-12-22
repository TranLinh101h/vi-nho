import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/app/so_cun_app.dart';
import 'package:so_cun/core/data/database.dart';
import 'package:so_cun/core/data/providers.dart';

void main() {
  test('release resource shrinking keeps the notification icon', () {
    final source = File(
      'lib/features/reminders/notifications.dart',
    ).readAsStringSync();
    final icon = RegExp(
      r"AndroidInitializationSettings\('(\w+)'\)",
    ).firstMatch(source)!.group(1);
    const res = 'android/app/src/main/res';
    expect(File('$res/drawable/$icon.xml').existsSync(), isTrue);
    expect(
      File('$res/raw/keep.xml').readAsStringSync(),
      contains('@drawable/$icon"'),
    );
  });

  for (final (name, daily, holiday, asks) in [
    ('daily reminder', true, false, true),
    ('special day', false, true, true),
    ('nothing', false, false, false),
  ]) {
    testWidgets(
      'returning user with $name enabled: asks for permission = $asks',
      (tester) async {
        AndroidFlutterLocalNotificationsPlugin.registerWith();
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final messenger = tester.binding.defaultBinaryMessenger;
        const notifications = MethodChannel(
          'dexterous.com/flutter/local_notifications',
        );
        const homeWidget = MethodChannel('home_widget');
        final calls = <String>[];
        messenger.setMockMethodCallHandler(notifications, (call) async {
          calls.add(call.method);
          return call.method == 'initialize';
        });
        messenger.setMockMethodCallHandler(
          homeWidget,
          (call) async =>
              call.method == 'initiallyLaunchedFromHomeWidget' ? null : true,
        );
        addTearDown(() {
          messenger.setMockMethodCallHandler(notifications, null);
          messenger.setMockMethodCallHandler(homeWidget, null);
        });

        final db = SoCunDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await db.saveSettings(
            AppSettingsCompanion(
              dailyReminderEnabled: Value(daily),
              lastOpenedDate: const Value('2026-01-01'),
            ),
          );
          final tet = (await db.select(db.reminders).get()).singleWhere(
            (item) => item.specialType == 'tet',
          );
          await db.saveReminder(
            RemindersCompanion(isEnabled: Value(holiday)),
            id: tet.id,
          );
        });
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: const SoCunApp(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 150));

        expect(calls, contains('initialize'));
        expect(
          calls.contains('requestNotificationsPermission'),
          asks,
          reason: '$calls',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }
}

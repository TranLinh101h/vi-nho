import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:image_picker/image_picker.dart';

import '../core/data/database.dart';
import '../core/data/providers.dart';
import '../core/format.dart';
import '../features/calendar/calendar.dart';
import '../features/expenses/expenses.dart';
import '../features/mascot/zodiac_mascot.dart';
import '../features/mascot/zodiac_picker.dart';
import '../features/mascot/zodiac_theme.dart';
import '../features/reminders/notifications.dart';
import '../features/reminders/reminders.dart';
import '../features/settings/privacy_policy.dart';
import '../features/settings/settings.dart';
import '../features/summary/summary.dart';
import '../features/tips/tips.dart';
import '../features/widget/android_widget.dart';
import '../l10n/localization.dart';
import 'design.dart';

class SoCunApp extends ConsumerStatefulWidget {
  const SoCunApp({super.key});
  @override
  ConsumerState<SoCunApp> createState() => _SoCunAppState();
}

class _SoCunAppState extends ConsumerState<SoCunApp>
    with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  final _notifications = SoCunNotifications();
  late final SoCunDatabase _db = ref.read(databaseProvider);
  late final TipStore _tipStore = TipStore(_db)..addListener(_onTip);
  late final GoRouter _router = GoRouter(
    navigatorKey: _navigator,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _Frame(path: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const CalendarPage()),
          GoRoute(
            path: '/summary',
            builder: (context, state) => const SummaryPage(),
          ),
          GoRoute(
            path: '/reminders',
            builder: (context, state) =>
                RemindersPage(requestPermission: _requestNotifications),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) =>
                SettingsPage(requestPermission: _requestNotifications),
            routes: [
              GoRoute(
                path: 'appearance',
                builder: (context, state) => const ZodiacPickerPage(),
              ),
              GoRoute(
                path: 'tips',
                builder: (context, state) => TipPage(store: _tipStore),
              ),
              GoRoute(
                path: 'privacy',
                builder: (context, state) => const PrivacyPolicyPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  StreamSubscription<Uri?>? _widgetClick;
  Timer? _clock;
  Timer? _pendingSync;
  Future<void> _syncQueue = Future.value();
  Future<void>? _opening;
  Future<bool>? _permission;
  bool _foreground = true;
  bool _expenseOpening = false;
  int _lastTips = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tipStore;
    _clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!_foreground || !mounted) return;
      final before = ref.read(todayProvider);
      ref.read(todayProvider.notifier).refresh();
      if (before != ref.read(todayProvider)) _recordOpen(refreshWelcome: true);
    });
    ref.listenManual(expensesProvider, (_, next) {
      if (next.hasValue) _scheduleSync();
    });
    ref.listenManual(settingsProvider, (_, next) {
      if (next.hasValue) _scheduleSync();
    });
    ref.listenManual(remindersProvider, (_, next) {
      if (next.hasValue) _scheduleSync();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    if (!mounted) return;
    _widgetClick = HomeWidget.widgetClicked.listen(
      (uri) {
        if (AndroidSpendingWidget.isAddLink(uri)) unawaited(_openExpense());
      },
      onError: (Object error) =>
          debugPrint('Could not receive widget link: $error'),
    );

    unawaited(_recordOpen(refreshWelcome: true, requestPermission: true));
    try {
      final launched = await HomeWidget.initiallyLaunchedFromHomeWidget();
      final recovery = await ImagePicker().retrieveLostData();
      final recovered = recovery.files?.firstOrNull;
      if (recovered != null || AndroidSpendingWidget.isAddLink(launched)) {
        unawaited(_openExpense(recovered: recovered));
      }
    } catch (error) {
      debugPrint('Could not read launch action: $error');
    }
  }

  Future<void> _openExpense({XFile? recovered}) async {
    final context = _navigator.currentContext;
    if (!mounted || context == null || _expenseOpening) return;
    _expenseOpening = true;
    try {
      await openExpenseEditor(
        context,
        date: dayOnly(DateTime.now()),
        recovered: recovered,
      );
    } finally {
      _expenseOpening = false;
    }
  }

  Future<void> _recordOpen({
    required bool refreshWelcome,
    bool requestPermission = false,
  }) {
    return _opening ??= _doRecordOpen(
      refreshWelcome,
      requestPermission,
    ).whenComplete(() => _opening = null);
  }

  Future<void> _doRecordOpen(
    bool refreshWelcome,
    bool requestPermission,
  ) async {
    try {
      final key = dateKey(DateTime.now());
      final config = await _db.settings();
      if (!mounted) return;
      if (refreshWelcome) {
        ref
            .read(welcomeProvider.notifier)
            .setDay(config.lastOpenedDate == key ? null : key);
      }
      if (config.lastOpenedDate != key) {
        await _db.saveSettings(
          AppSettingsCompanion(lastOpenedDate: Value(key)),
        );
      }
      // Ask on every launch, not only the first: Android stops showing the
      // prompt by itself once the user has declined it twice.
      if (requestPermission && await _wantsNotifications(config)) {
        await _requestNotifications();
      }
      _scheduleSync();
    } catch (error) {
      debugPrint('Could not record app launch: $error');
    }
  }

  Future<bool> _wantsNotifications(AppSetting config) async =>
      config.dailyReminderEnabled ||
      (await _db.select(_db.reminders).get()).any((item) => item.isEnabled);

  Future<bool> _requestNotifications() {
    return _permission ??= _doRequestNotifications().whenComplete(
      () => _permission = null,
    );
  }

  Future<bool> _doRequestNotifications() async {
    final allowed = await _notifications.requestPermission();
    _scheduleSync();
    return allowed;
  }

  void _onTip() {
    if (_tipStore.successes <= _lastTips) return;
    _lastTips = _tipStore.successes;
    final context = _navigator.currentContext;
    if (context != null && mounted) {
      final zodiac = ZodiacThemeRegistry.byId(
        ref.read(settingsProvider).value?.zodiacId,
      );
      unawaited(showTipThanks(context, zodiac));
    }
  }

  void _scheduleSync() {
    if (!mounted) return;
    _pendingSync?.cancel();
    _pendingSync = Timer(const Duration(milliseconds: 70), () {
      _syncQueue = _syncQueue.then((_) => _syncDevice());
    });
  }

  Future<void> _syncDevice() async {
    if (!mounted) return;
    try {
      final (settings, expenses, reminders) = await _db.transaction(
        () async => (
          await _db.settings(),
          await _db.select(_db.expenses).get(),
          await _db.select(_db.reminders).get(),
        ),
      );
      await Future.wait([
        _reportSync(
          'widget',
          () => AndroidSpendingWidget.sync(settings, expenses),
        ),
        _reportSync(
          'notifications',
          () => _notifications.sync(settings, reminders),
        ),
      ]);
    } catch (error) {
      debugPrint('Could not sync app: $error');
    }
  }

  Future<void> _reportSync(
    String name,
    Future<void> Function() operation,
  ) async {
    try {
      await operation();
    } catch (error) {
      debugPrint('Could not sync $name: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _foreground = false;
    } else if (state == AppLifecycleState.resumed && !_foreground) {
      _foreground = true;
      ref.read(todayProvider.notifier).refresh();
      unawaited(_recordOpen(refreshWelcome: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _pendingSync?.cancel();
    unawaited(_widgetClick?.cancel());
    _tipStore.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final zodiac = ZodiacThemeRegistry.byId(settings?.zodiacId);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.brandName,
      debugShowCheckedModeBanner: false,
      theme: walletTheme(zodiac),
      themeAnimationDuration: const Duration(milliseconds: 275),
      routerConfig: _router,
      locale: walletLocale(settings?.localeCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
  }
}

class _Frame extends ConsumerWidget {
  const _Frame({required this.path, required this.child});
  final String path;
  final Widget child;
  static const paths = ['/', '/summary', '/reminders'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = paths.indexOf(path);
    final inSettings = path == '/settings' || path.startsWith('/settings/');
    final pageTitle = switch (path) {
      '/settings/appearance' => context.l10n.appearance,
      '/settings/tips' => context.l10n.tipTitle,
      '/settings/privacy' => context.l10n.privacy,
      _ => context.l10n.settings,
    };
    final strings = context.l10n;
    final settings = ref.watch(settingsProvider).value;
    final zodiac = ZodiacThemeRegistry.byId(settings?.zodiacId);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          systemNavigationBarColor: colors.surface,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        leading: inSettings
            ? BackButton(
                key: const Key('settings-back'),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(path == '/settings' ? '/' : '/settings');
                  }
                },
              )
            : null,
        titleSpacing: inSettings ? 0 : 16,
        title: inSettings
            ? Text(
                pageTitle,
                key: const Key('settings-page-title'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              )
            : Row(
                children: [
                  ZodiacMascot(
                    key: const Key('header-mascot'),
                    zodiac: zodiac,
                    size: 38,
                    avatar: true,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      walletName(settings?.bookName, strings),
                      key: const Key('wallet-header-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
        actions: inSettings
            ? null
            : [
                IconButton(
                  key: const Key('open-settings'),
                  tooltip: strings.settings,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings_rounded),
                ),
                const SizedBox(width: 8),
              ],
      ),
      body: SafeArea(top: false, bottom: index < 0, child: child),
      bottomNavigationBar: index < 0
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (index) => context.go(paths[index]),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: strings.calendar,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bar_chart_rounded),
                  label: strings.summary,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.notifications_outlined),
                  label: strings.reminders,
                ),
              ],
            ),
    );
  }
}

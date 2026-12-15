import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';

import '../../app/design.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../core/format.dart';
import '../../core/vnd_input_formatter.dart';
import '../../l10n/localization.dart';
import '../mascot/zodiac_mascot.dart';
import '../mascot/zodiac_theme.dart';
import '../widget/android_widget.dart';
import 'backup.dart';
import 'backup_documents.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, required this.requestPermission});
  final Future<bool> Function() requestPermission;
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _busy = false;

  Future<void> _update(AppSettingsCompanion changes, {bool ask = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(databaseProvider).saveSettings(changes);
      if (ask && !await widget.requestPermission() && mounted) {
        showMessage(context, context.l10n.notificationPermission);
      }
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.settingsSaveError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backup({required bool restore}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final handler = SoCunBackup(ref.read(databaseProvider));
    try {
      if (restore) {
        final source = await BackupDocuments.open();
        if (source == null) return;
        try {
          if (!mounted) return;
          if (!await confirm(
            context,
            context.l10n.restoreQuestion,
            context.l10n.restoreWarning,
            context.l10n.restore,
          )) {
            return;
          }
          await handler.restore(source);
          if (mounted) showMessage(context, context.l10n.restoreSuccess);
        } finally {
          await source.delete();
        }
      } else {
        final bytes = await handler.export();
        if (bytes.length > SoCunBackup.maxBackupBytes) {
          if (mounted) showMessage(context, context.l10n.backupTooLarge);
          return;
        }
        final saved = await BackupDocuments.save(
          'tinywallet-${dateKey(DateTime.now())}.json',
          bytes,
        );
        if (saved && mounted) showMessage(context, context.l10n.backupSaved);
      }
    } on FormatException {
      if (mounted) {
        showMessage(context, context.l10n.backupInvalid);
      }
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          restore ? context.l10n.restoreError : context.l10n.backupError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pin() async {
    try {
      if (await HomeWidget.isRequestPinWidgetSupported() == true) {
        await HomeWidget.requestPinWidget(
          qualifiedAndroidName: AndroidSpendingWidget.name,
        );
        return;
      }
    } catch (_) {
      // Some launchers only support adding a widget from the home screen.
    }
    if (mounted) {
      showMessage(context, context.l10n.pinHelp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    if (settings.hasError) {
      return Center(child: Text(context.l10n.settingsReadError));
    }
    final config = settings.value;
    if (config == null) return const Center(child: CircularProgressIndicator());
    final time = TimeOfDay(
      hour: config.dailyReminderHour,
      minute: config.dailyReminderMinute,
    );
    final timeText = time.format(context);
    final zodiac = ZodiacThemeRegistry.byId(config.zodiacId);
    final strings = context.l10n;
    final sampleLimit = config.dailyBudgetLimit;
    final sample = sampleLimit == 0 ? 185000 : (sampleLimit * 0.925).round();

    return PageList(
      children: [
        _WalletNameForm(
          key: ValueKey(config.bookName),
          customName: config.bookName,
          enabled: !_busy,
          onSave: (name) =>
              _update(AppSettingsCompanion(bookName: Value(name))),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(strings.appearance, icon: Icons.palette_outlined),
              const SizedBox(height: 10),
              Material(
                color: zodiac.surface,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: const Key('choose-appearance'),
                  leading: ZodiacMascot(zodiac: zodiac, avatar: true, size: 46),
                  title: Text(
                    zodiac.name(strings),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: zodiac.primary),
                      const SizedBox(width: 5),
                      Flexible(child: Text(strings.zodiacThemeColors)),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings/appearance'),
                ),
              ),
            ],
          ),
        ),
        _BudgetForm(
          config: config,
          disabled: _busy,
          onSave: (daily, monthly) => _update(
            AppSettingsCompanion(
              dailyBudgetLimit: Value(daily),
              monthlyBudgetLimit: Value(monthly),
            ),
          ),
          reminder: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                strings.dailyReminder,
                icon: Icons.notifications_active_outlined,
                trailing: Switch(
                  value: config.dailyReminderEnabled,
                  onChanged: _busy
                      ? null
                      : (value) => _update(
                          AppSettingsCompanion(
                            dailyReminderEnabled: Value(value),
                          ),
                          ask: value,
                        ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                ),
                onPressed: _busy
                    ? null
                    : () async {
                        final chosen = await showTimePicker(
                          context: context,
                          initialTime: time,
                        );
                        if (chosen != null && mounted) {
                          await _update(
                            AppSettingsCompanion(
                              dailyReminderHour: Value(chosen.hour),
                              dailyReminderMinute: Value(chosen.minute),
                            ),
                            ask: config.dailyReminderEnabled,
                          );
                        }
                      },
                icon: const Icon(Icons.schedule, size: 17),
                label: Text(timeText),
              ),
              const SizedBox(height: 5),
              Text(
                context.l10n.reminderTimeHint(timeText),
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(strings.language, icon: Icons.translate_rounded),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'vi',
                    label: Text(strings.languageVietnamese),
                  ),
                  ButtonSegment(
                    value: 'en',
                    label: Text(strings.languageEnglish),
                  ),
                ],
                selected: {walletLocale(config.localeCode).languageCode},
                onSelectionChanged: _busy
                    ? null
                    : (codes) => _update(
                        AppSettingsCompanion(localeCode: Value(codes.single)),
                      ),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(strings.widgetPreview, icon: Icons.widgets_outlined),
              const SizedBox(height: 10),
              _WidgetPreview(
                config: config,
                zodiac: zodiac,
                amount: 0,
                limit: 0,
              ),
              const SizedBox(height: 8),
              _WidgetPreview(
                config: config,
                zodiac: zodiac,
                amount: sample,
                limit: sampleLimit,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pin,
                icon: const Icon(Icons.push_pin_outlined),
                label: Text(strings.pinWidget),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(strings.dataAndSupport, icon: Icons.folder_outlined),
              const SizedBox(height: 12),
              SectionTitle(strings.backups),
              const SizedBox(height: 4),
              Text(
                context.l10n.backupDescription,
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _backup(restore: false),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: Text(context.l10n.backup),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _backup(restore: true),
                    icon: const Icon(Icons.upload_file_outlined, size: 16),
                    label: Text(context.l10n.restore),
                  ),
                ],
              ),
              const Divider(height: 24),
              SectionTitle(strings.tipTitle, icon: Icons.favorite_border),
              if (config.hasTippedSupporter) ...[
                const SizedBox(height: 4),
                Text(
                  strings.tipThanks,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
              const SizedBox(height: 7),
              FilledButton.icon(
                onPressed: () => context.push('/settings/tips'),
                icon: Icon(
                  config.hasTippedSupporter
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text(strings.supportOptions),
              ),
              const Divider(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: zodiac.primary,
                ),
                title: Semantics(
                  header: true,
                  child: Text(
                    strings.privacy,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/settings/privacy'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BudgetForm extends StatefulWidget {
  const _BudgetForm({
    required this.config,
    required this.disabled,
    required this.onSave,
    required this.reminder,
  });
  final AppSetting config;
  final Widget reminder;
  final bool disabled;
  final Future<void> Function(int, int) onSave;
  @override
  State<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<_BudgetForm> {
  final _key = GlobalKey<FormState>();
  late final _daily = TextEditingController(
    text: number(widget.config.dailyBudgetLimit),
  );
  late final _monthly = TextEditingController(
    text: number(widget.config.monthlyBudgetLimit),
  );

  @override
  void didUpdateWidget(covariant _BudgetForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.dailyBudgetLimit != widget.config.dailyBudgetLimit) {
      _daily.text = number(widget.config.dailyBudgetLimit);
    }
    if (oldWidget.config.monthlyBudgetLimit !=
        widget.config.monthlyBudgetLimit) {
      _monthly.text = number(widget.config.monthlyBudgetLimit);
    }
  }

  @override
  void dispose() {
    _daily.dispose();
    _monthly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Panel(
    child: Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(context.l10n.spendingGoals, icon: Icons.flag_outlined),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final daily = _input(context.l10n.dailyLimit, _daily);
              final monthly = _input(context.l10n.monthlyLimit, _monthly);
              if (constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20) {
                return Column(
                  children: [daily, const SizedBox(height: 12), monthly],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: daily),
                  const SizedBox(width: 10),
                  Expanded(child: monthly),
                ],
              );
            },
          ),
          const SizedBox(height: 11),
          Text(
            context.l10n.budgetHelp,
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: widget.disabled
                ? null
                : () async {
                    if (!_key.currentState!.validate()) return;
                    FocusScope.of(context).unfocus();
                    await widget.onSave(
                      parseAmount(_daily.text)!,
                      parseAmount(_monthly.text)!,
                    );
                    if (mounted) {
                      _daily.text = number(parseAmount(_daily.text)!);
                      _monthly.text = number(parseAmount(_monthly.text)!);
                    }
                  },
            child: Text(context.l10n.saveBudget),
          ),
          const Divider(height: 20),
          widget.reminder,
        ],
      ),
    ),
  );

  Widget _input(String label, TextEditingController controller) =>
      TextFormField(
        controller: controller,
        enabled: !widget.disabled,
        keyboardType: TextInputType.number,
        style: figures,
        decoration: InputDecoration(labelText: label, suffixText: '₫'),
        inputFormatters: const [VndInputFormatter()],
        validator: (value) => parseAmount(value ?? '') == null
            ? context.l10n.invalidBudget
            : null,
      );
}

class _WidgetPreview extends StatelessWidget {
  const _WidgetPreview({
    required this.config,
    required this.zodiac,
    required this.amount,
    required this.limit,
  });
  final AppSetting config;
  final ZodiacTheme zodiac;
  final int amount;
  final int limit;
  @override
  Widget build(BuildContext context) => Panel(
    color: zodiac.surface,
    padding: const EdgeInsets.all(10),
    child: Row(
      children: [
        if (amount == 0 && zodiac.id == ZodiacId.dog)
          Image.asset(
            'assets/mascot/corgi_waiting.png',
            width: 49,
            height: 49,
            excludeFromSemantics: true,
          )
        else
          ZodiacMascot(zodiac: zodiac, size: 49),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                walletName(config.bookName, context.l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: zodiac.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                amount == 0
                    ? context.l10n.widgetEmpty
                    : '${money(amount)} / ${limit == 0 ? context.l10n.unlimited : money(limit)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              if (amount > 0 && limit > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: BudgetBar(ratio: budgetRatio(amount, limit)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 7),
        BadgeText(
          amount == 0 ? context.l10n.widgetAdd : '+',
          color: zodiac.tint,
        ),
      ],
    ),
  );
}

class _WalletNameForm extends StatefulWidget {
  const _WalletNameForm({
    super.key,
    required this.customName,
    required this.enabled,
    required this.onSave,
  });
  final String? customName;
  final bool enabled;
  final ValueChanged<String?> onSave;

  @override
  State<_WalletNameForm> createState() => _WalletNameFormState();
}

class _WalletNameFormState extends State<_WalletNameForm> {
  late final _name = TextEditingController(text: widget.customName);

  void _save() {
    final name = _name.text.trim();
    FocusScope.of(context).unfocus();
    widget.onSave(name.isEmpty ? null : name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(strings.bookName, icon: Icons.edit_note_outlined),
          const SizedBox(height: 10),
          TextField(
            key: const Key('wallet-name-entry'),
            controller: _name,
            enabled: widget.enabled,
            maxLength: maxWalletNameLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: strings.brandName,
              helperText: strings.bookNameHint,
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
          const SizedBox(height: 5),
          FilledButton(
            key: const Key('save-wallet-name'),
            onPressed: widget.enabled ? _save : null,
            child: Text(strings.saveName),
          ),
        ],
      ),
    );
  }
}

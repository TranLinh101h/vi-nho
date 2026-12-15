import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/localization.dart';
import '../../app/design.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../core/format.dart';
import 'lunar.dart';
import 'recurrence.dart';

class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key, required this.requestPermission});
  final Future<bool> Function() requestPermission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    if (reminders.hasError) {
      return Center(child: Text(context.l10n.remindersError));
    }
    final data = reminders.value;
    if (data == null) return const Center(child: CircularProgressIndicator());
    final db = ref.read(databaseProvider);
    final now = DateTime.now();
    final personal = data.where((reminder) => !reminder.isSpecialDay).toList()
      ..sort((a, b) {
        final nextA = nextReminderOnOrAfter(a, now);
        final nextB = nextReminderOnOrAfter(b, now);
        if (nextA == null) {
          return nextB == null ? b.scheduledAt.compareTo(a.scheduledAt) : 1;
        }
        if (nextB == null) return -1;
        return nextA.compareTo(nextB);
      });

    Future<void> toggle(Reminder reminder, bool enabled) async {
      try {
        await db.saveReminder(
          RemindersCompanion(isEnabled: Value(enabled)),
          id: reminder.id,
        );
        if (enabled && !await requestPermission() && context.mounted) {
          showMessage(context, context.l10n.notificationPermission);
        }
      } catch (_) {
        if (context.mounted) {
          showMessage(context, context.l10n.reminderUpdateError);
        }
      }
    }

    void edit([Reminder? reminder]) {
      showSheet<void>(
        context,
        _ReminderEditor(
          reminder: reminder,
          requestPermission: requestPermission,
        ),
      );
    }

    return PageList(
      children: [
        Text(
          context.l10n.reminders,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          context.l10n.reminderIntro,
          style: TextStyle(color: muted, fontSize: 12),
        ),
        SectionTitle(
          context.l10n.myReminders,
          trailing: FilledButton.icon(
            onPressed: edit,
            icon: const Icon(Icons.add, size: 16),
            label: Text(
              context.l10n.addReminder,
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
        if (personal.isEmpty) Panel(child: Text(context.l10n.emptyReminders)),
        for (final reminder in personal)
          _ReminderTile(
            icon: Icons.event_note_outlined,
            title: reminder.title,
            subtitle: _reminderDate(context, reminder, now),
            badge: RepeatType.of(reminder.repeatType).label(context.l10n),
            enabled: reminder.isEnabled,
            onToggle: (enabled) => toggle(reminder, enabled),
            onTap: () => edit(reminder),
          ),
        SectionTitle(
          context.l10n.specialDays,
          trailing: Text(
            context.l10n.lunarSolar,
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ),
        for (final day in SpecialDay.values)
          if (data.where((item) => item.specialType == day.id).firstOrNull
              case final reminder?)
            _ReminderTile(
              icon: switch (day) {
                SpecialDay.fullMoon => Icons.dark_mode_outlined,
                SpecialDay.christmas => Icons.park_outlined,
                SpecialDay.tet => Icons.celebration_outlined,
              },
              title: day.label(context.l10n),
              subtitle: day.subtitle(context.l10n),
              badge: _specialDate(context, day, now),
              enabled: reminder.isEnabled,
              onToggle: (enabled) => toggle(reminder, enabled),
            ),
      ],
    );
  }

  String? _specialDate(BuildContext context, SpecialDay day, DateTime now) {
    final date = day.nextOnOrAfter(now);
    return date == null
        ? null
        : MaterialLocalizations.of(context).formatCompactDate(date);
  }

  String _reminderDate(BuildContext context, Reminder reminder, DateTime now) {
    final date = nextReminderOnOrAfter(reminder, now);
    final original = reminder.scheduledAt.toLocal();
    return date == null
        ? '${MaterialLocalizations.of(context).formatCompactDate(original)} • ${timeLabel(original)} • ${context.l10n.pastReminder}'
        : '${MaterialLocalizations.of(context).formatCompactDate(date)} • ${timeLabel(date)}';
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.enabled,
    required this.onToggle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      leading: IconTile(icon, tint: enabled ? peach : sage, size: 37),
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
          if (badge != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: BadgeText(badge!, color: sage),
            ),
        ],
      ),
      trailing: Semantics(
        label: context.l10n.notificationFor(title),
        child: Switch(value: enabled, onChanged: onToggle),
      ),
      onTap: onTap,
    ),
  );
}

class _ReminderEditor extends ConsumerStatefulWidget {
  const _ReminderEditor({
    required this.reminder,
    required this.requestPermission,
  });
  final Reminder? reminder;
  final Future<bool> Function() requestPermission;
  @override
  ConsumerState<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends ConsumerState<_ReminderEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.reminder?.title);
  late DateTime _date =
      widget.reminder?.scheduledAt.toLocal() ??
      DateTime.now().add(const Duration(hours: 1));
  late TimeOfDay _time = TimeOfDay.fromDateTime(_date);
  late RepeatType _repeat = RepeatType.of(
    widget.reminder?.repeatType ?? 'none',
  );
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    final date = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    if (_repeat == RepeatType.none &&
        !date.isAfter(DateTime.now()) &&
        (widget.reminder == null ||
            !date.isAtSameMomentAs(widget.reminder!.scheduledAt))) {
      showMessage(context, context.l10n.futureReminder);
      return;
    }
    final db = ref.read(databaseProvider);
    final notifier = ScaffoldMessenger.of(context);
    final permissionMessage = context.l10n.notificationPermission;
    final enabled = widget.reminder?.isEnabled ?? true;
    setState(() => _saving = true);
    try {
      await db.saveReminder(
        RemindersCompanion.insert(
          title: _title.text.trim(),
          scheduledAt: date,
          repeatType: Value(_repeat.name),
          isEnabled: Value(enabled),
        ),
        id: widget.reminder?.id,
      );
      if (!mounted) return;
      Navigator.pop(context);
      if (enabled && !await widget.requestPermission() && notifier.mounted) {
        notifier.showSnackBar(SnackBar(content: Text(permissionMessage)));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showMessage(context, context.l10n.saveReminderError);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: SheetBody(
      children: [
        SheetTitle(
          widget.reminder == null
              ? context.l10n.newReminder
              : context.l10n.editReminder,
        ),
        TextFormField(
          controller: _title,
          enabled: !_saving,
          maxLength: 120,
          decoration: InputDecoration(labelText: context.l10n.reminderName),
          validator: (value) => value == null || value.trim().isEmpty
              ? context.l10n.requireReminderName
              : null,
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saving
                    ? null
                    : () async {
                        final date = await pickDate(context, _date);
                        if (mounted && date != null) {
                          setState(() => _date = date);
                        }
                      },
                icon: const Icon(Icons.event_outlined, size: 17),
                label: Text(
                  MaterialLocalizations.of(context).formatCompactDate(_date),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _saving
                    ? null
                    : () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _time,
                        );
                        if (mounted && time != null) {
                          setState(() => _time = time);
                        }
                      },
                icon: const Icon(Icons.schedule, size: 17),
                label: Text(_time.format(context)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        DropdownButtonFormField<RepeatType>(
          initialValue: _repeat,
          decoration: InputDecoration(labelText: context.l10n.repeat),
          items: [
            for (final option in RepeatType.values)
              DropdownMenuItem(
                value: option,
                child: Text(option.label(context.l10n)),
              ),
          ],
          onChanged: _saving
              ? null
              : (action) => setState(() => _repeat = action!),
        ),
        const SizedBox(height: 15),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(context.l10n.saveReminder),
        ),
        if (widget.reminder != null)
          TextButton.icon(
            onPressed: _saving
                ? null
                : () async {
                    final db = ref.read(databaseProvider);
                    if (!await confirm(
                      context,
                      context.l10n.deleteReminderQuestion,
                      context.l10n.deleteReminderInfo,
                      context.l10n.delete,
                    )) {
                      return;
                    }
                    try {
                      await db.removeReminder(widget.reminder!.id);
                      if (context.mounted) Navigator.pop(context);
                    } catch (_) {
                      if (context.mounted) {
                        showMessage(context, context.l10n.deleteReminderError);
                      }
                    }
                  },
            icon: const Icon(Icons.delete_outline),
            label: Text(context.l10n.deleteReminder),
          ),
      ],
    ),
  );
}

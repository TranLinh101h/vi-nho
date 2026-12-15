import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/localization.dart';
import '../../app/design.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../core/format.dart';
import '../expenses/expenses.dart';
import '../mascot/zodiac_mascot.dart';
import '../mascot/zodiac_theme.dart';
import '../mascot/mood.dart';
import '../reminders/lunar.dart';
import '../reminders/recurrence.dart';
import 'month_picker.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});
  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _selected = dayOnly(ref.read(todayProvider));

  void _setMonth(DateTime month) {
    final last = DateTime(month.year, month.month + 1, 0).day;
    setState(
      () => _selected = DateTime(
        month.year,
        month.month,
        _selected.day.clamp(1, last),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final welcome = ref.watch(welcomeProvider);
    final expenses = ref.watch(expensesProvider);
    final settings = ref.watch(settingsProvider);
    final reminders = ref.watch(remindersProvider).value ?? [];
    if (expenses.hasError || settings.hasError) {
      return Center(child: Text(context.l10n.expenseReadError));
    }
    final all = expenses.value;
    final config = settings.value;
    if (all == null || config == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final todayKey = dateKey(today);
    final selectedKey = dateKey(_selected);
    final selectedMonth = selectedKey.substring(0, 7);
    final currentMonth = todayKey.substring(0, 7);
    final dayExpenses = all.where((item) => item.date == selectedKey).toList();
    final dayAmount = sumExpenses(dayExpenses);
    final monthAmount = sumExpenses(
      all.where((item) => item.date.startsWith(selectedMonth)),
    );
    final todayAmount = sumExpenses(all.where((item) => item.date == todayKey));
    final currentMonthAmount = sumExpenses(
      all.where((item) => item.date.startsWith(currentMonth)),
    );
    final mood = MascotMoodEngine.evaluate(
      todayTotal: todayAmount,
      monthTotal: currentMonthAmount,
      dailyBudgetLimit: config.dailyBudgetLimit,
      monthlyBudgetLimit: config.monthlyBudgetLimit,
      today: today,
      lastOpenedDate: welcome == todayKey ? '' : todayKey,
    );
    final events = _events(context, reminders, _selected);
    final zodiac = ZodiacThemeRegistry.byId(config.zodiacId);

    final calendar = _CalendarGrid(
      selected: _selected,
      today: today,
      expenses: all,
      reminders: reminders,
      onDay: (date) => setState(() => _selected = date),
      onMonth: _setMonth,
      onToday: () => setState(() => _selected = dayOnly(today)),
    );

    return PageList(
      children: [
        if (zodiac.id == ZodiacId.cat) calendar,
        _MascotBudgetCard(
          zodiac: zodiac,
          mood: mood,
          today: todayAmount,
          dailyLimit: config.dailyBudgetLimit,
          month: currentMonthAmount,
          monthlyLimit: config.monthlyBudgetLimit,
        ),
        Row(
          children: [
            Expanded(
              child: _TotalTile(
                context.l10n.selectedDaySpent,
                dayAmount,
                detail:
                    zodiac.id == ZodiacId.cat || zodiac.id == ZodiacId.dragon
                    ? MaterialLocalizations.of(
                        context,
                      ).formatCompactDate(_selected)
                    : null,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _TotalTile(
                context.l10n.selectedMonthSpent,
                monthAmount,
                emphasized: true,
                detail:
                    zodiac.id == ZodiacId.cat || zodiac.id == ZodiacId.dragon
                    ? monthLabel(context, _selected)
                    : null,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => openExpenseEditor(context, date: _selected),
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  context.l10n.addExpense,
                  maxLines: 1,
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () =>
                    openExpenseEditor(context, date: _selected, scanning: true),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(
                  context.l10n.scanReceipt,
                  maxLines: 1,
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        if (zodiac.id != ZodiacId.cat) calendar,
        SectionTitle(
          context.l10n.daySpending(
            MaterialLocalizations.of(context).formatCompactDate(_selected),
          ),
          trailing: Text(
            context.l10n.expenseCount(dayExpenses.length),
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ),
        if (dayExpenses.isNotEmpty)
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Column(
              children: [
                for (var index = 0; index < dayExpenses.length; index++) ...[
                  if (index > 0) const Divider(height: 1, color: border),
                  ExpenseRow(dayExpenses[index]),
                ],
              ],
            ),
          )
        else
          Panel(
            child: Column(
              children: [
                if (zodiac.id == ZodiacId.dog)
                  Image.asset(
                    'assets/mascot/corgi_empty.png',
                    width: 116,
                    height: 77,
                    excludeFromSemantics: true,
                  )
                else
                  ZodiacMascot(zodiac: zodiac, size: 77),
                const SizedBox(height: 7),
                Text(
                  context.l10n.emptyDay,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () => openExpenseEditor(context, date: _selected),
                  child: Text(context.l10n.firstExpense),
                ),
              ],
            ),
          ),
        Material(
          color: const Color(0xfff9eee4),
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
            leading: const IconTile(Icons.event_outlined, size: 35),
            title: Text(
              context.l10n.events,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: Text(
              events.isEmpty ? context.l10n.emptyEvents : events.join('\n'),
              style: const TextStyle(fontSize: 11, color: muted),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/reminders'),
          ),
        ),
      ],
    );
  }

  List<String> _events(
    BuildContext context,
    List<Reminder> reminders,
    DateTime date,
  ) => [
    for (final event in VietnameseLunarCalendar.eventsOn(date))
      if (event == SpecialDay.fullMoon)
        context.l10n.fullMoonMonth(
          VietnameseLunarCalendar.fromSolar(date).month,
        )
      else
        event.label(context.l10n),
    for (final reminder in reminders)
      if (reminder.isEnabled &&
          !reminder.isSpecialDay &&
          reminderOccursOn(reminder, date))
        '${reminder.title} • ${timeLabel(reminder.scheduledAt.toLocal())}',
  ];
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.selected,
    required this.today,
    required this.expenses,
    required this.reminders,
    required this.onDay,
    required this.onMonth,
    required this.onToday,
  });
  final DateTime selected;
  final DateTime today;
  final List<Expense> expenses;
  final List<Reminder> reminders;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<DateTime> onMonth;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(selected.year, selected.month);
    final offset = first.weekday - 1;
    final days = DateUtils.getDaysInMonth(first.year, first.month);
    final rows = (offset + days + 6) ~/ 7;
    final daysWithExpenses = expenses.map((entry) => entry.date).toSet();
    final personal = reminders
        .where((item) => item.isEnabled && !item.isSpecialDay)
        .toList();
    return Panel(
      padding: const EdgeInsets.fromLTRB(7, 5, 7, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.l10n.previousMonth,
                visualDensity: VisualDensity.compact,
                onPressed: selected.year == 1900 && selected.month == 1
                    ? null
                    : () =>
                          onMonth(DateTime(selected.year, selected.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                  ),
                  onPressed: () async {
                    final month = await pickMonth(context, first);
                    if (month != null) onMonth(month);
                  },
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          monthLabel(context, selected),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        const Icon(Icons.expand_more, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.nextMonth,
                visualDensity: VisualDensity.compact,
                onPressed: selected.year == 2200 && selected.month == 12
                    ? null
                    : () =>
                          onMonth(DateTime(selected.year, selected.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
              TextButton(
                onPressed: onToday,
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                ),
                child: Text(
                  context.l10n.today,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              for (
                var weekday = DateTime.monday;
                weekday <= DateTime.sunday;
                weekday++
              )
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        MaterialLocalizations.of(
                          context,
                        ).narrowWeekdays[weekday % 7],
                        style: const TextStyle(
                          fontSize: 11,
                          color: muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _day(
                      context,
                      DateTime(
                        first.year,
                        first.month,
                        row * 7 + column + 1 - offset,
                      ),
                      daysWithExpenses,
                      personal,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(
    BuildContext context,
    DateTime date,
    Set<String> charges,
    List<Reminder> personal,
  ) {
    if (date.month != selected.month) return const SizedBox(height: 41);
    final active = DateUtils.isSameDay(date, selected);
    final isToday = DateUtils.isSameDay(date, today);
    final paid = charges.contains(dateKey(date));
    final special = VietnameseLunarCalendar.eventsOn(date).isNotEmpty;
    final reminder = personal.any((item) => reminderOccursOn(item, date));
    return Semantics(
      button: true,
      selected: active,
      label: MaterialLocalizations.of(context).formatFullDate(date),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: date.year < 1900 || date.year > 2200 ? null : () => onDay(date),
        child: Container(
          height: 39,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: active
                ? Theme.of(context).colorScheme.primary
                : isToday
                ? Theme.of(context).colorScheme.secondaryContainer
                : null,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 12,
                  color: active
                      ? Colors.white
                      : date.weekday == DateTime.sunday
                      ? terra
                      : ink,
                  fontWeight: active || isToday
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (paid) _dot(active ? Colors.white : terra),
                    if (special) _dot(active ? sage : green),
                    if (reminder) _dot(active ? peach : orange),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) => Container(
    width: 4,
    height: 4,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _MascotBudgetCard extends StatelessWidget {
  const _MascotBudgetCard({
    required this.zodiac,
    required this.mood,
    required this.today,
    required this.dailyLimit,
    required this.month,
    required this.monthlyLimit,
  });

  final ZodiacTheme zodiac;
  final MascotMood mood;
  final int today;
  final int dailyLimit;
  final int month;
  final int monthlyLimit;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final canPlaceBudgetBesideArt =
        zodiac.id == ZodiacId.cat || zodiac.id == ZodiacId.dragon;
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BadgeText(
          moodLabel(strings, mood),
          color: switch (mood) {
            MascotMood.panicDaily => const Color(0xffffe9c8),
            MascotMood.sickDirtyMonthly => const Color(0xfffee2df),
            _ => sage,
          },
        ),
        const SizedBox(height: 6),
        Text(
          zodiac.dialogue(strings, mood),
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
    final budgets = Column(
      children: [
        _BudgetLine(label: strings.dailyLimit, spent: today, limit: dailyLimit),
        const SizedBox(height: 8),
        _BudgetLine(
          label: strings.monthlyLimit,
          spent: month,
          limit: monthlyLimit,
        ),
      ],
    );
    return Panel(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide =
              canPlaceBudgetBesideArt &&
              constraints.maxWidth >= 264 &&
              MediaQuery.textScalerOf(context).scale(12) <= 17;
          final mascot = ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: ZodiacMascot(
              zodiac: zodiac,
              mood: mood,
              size: 80,
              animated: true,
            ),
          );
          return Column(
            children: [
              Row(
                children: [
                  mascot,
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        description,
                        if (sideBySide) ...[const SizedBox(height: 8), budgets],
                      ],
                    ),
                  ),
                ],
              ),
              if (!sideBySide) ...[const SizedBox(height: 9), budgets],
            ],
          );
        },
      ),
    );
  }
}

class _BudgetLine extends StatelessWidget {
  const _BudgetLine({
    required this.label,
    required this.spent,
    required this.limit,
  });
  final String label;
  final int spent;
  final int limit;
  @override
  Widget build(BuildContext context) {
    final ratio = budgetRatio(spent, limit);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: Text(
                  limit > 0
                      ? '${number(spent)} / ${money(limit)}'
                      : context.l10n.unlimited,
                  style: figures.copyWith(
                    fontSize: 10,
                    color: limit > 0 ? budgetColor(ratio) : muted,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        BudgetBar(ratio: ratio, label: label),
      ],
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile(
    this.label,
    this.total, {
    this.emphasized = false,
    this.detail,
  });
  final String label;
  final int total;
  final bool emphasized;
  final String? detail;
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            money(total),
            style: figures.copyWith(
              fontSize: 18,
              color: emphasized ? Theme.of(context).colorScheme.primary : ink,
            ),
          ),
        ),
        if (detail case final detail?) ...[
          const SizedBox(height: 4),
          Text(detail, style: const TextStyle(color: muted, fontSize: 11)),
        ],
      ],
    ),
  );
}

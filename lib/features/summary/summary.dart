import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/localization.dart';
import '../../app/design.dart';
import '../../core/categories.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../core/format.dart';
import '../calendar/month_picker.dart';
import '../expenses/expenses.dart';

class SummaryPage extends ConsumerStatefulWidget {
  const SummaryPage({super.key});
  @override
  ConsumerState<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends ConsumerState<SummaryPage> {
  bool _monthly = true;
  late DateTime _date = dayOnly(ref.read(todayProvider));

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expensesProvider);
    final settings = ref.watch(settingsProvider);
    if (expenses.hasError || settings.hasError) {
      return Center(child: Text(context.l10n.summaryError));
    }
    final all = expenses.value;
    final config = settings.value;
    if (all == null || config == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final period = _monthly ? dateKey(_date).substring(0, 7) : dateKey(_date);
    final scoped = all.where((expense) => expense.date.startsWith(period));
    final total = sumExpenses(scoped);
    final limit = _monthly
        ? config.monthlyBudgetLimit
        : config.dailyBudgetLimit;
    final difference = limit - total;
    final byCategory = <Category, List<Expense>>{};
    for (final expense in scoped) {
      final category = Category.fromId(expense.categoryId);
      (byCategory[category] ??= []).add(expense);
    }
    final items = byCategory.entries.toList()
      ..sort((a, b) {
        final amount = sumExpenses(b.value).compareTo(sumExpenses(a.value));
        return amount == 0 ? a.key.index.compareTo(b.key.index) : amount;
      });

    return PageList(
      children: [
        Row(
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(context.l10n.day)),
                ButtonSegment(value: true, label: Text(context.l10n.month)),
              ],
              showSelectedIcon: false,
              selected: {_monthly},
              onSelectionChanged: (value) =>
                  setState(() => _monthly = value.single),
            ),
            const Spacer(),
            Flexible(
              flex: 4,
              child: TextButton(
                onPressed: () async {
                  final date = _monthly
                      ? await pickMonth(context, _date)
                      : await pickDate(context, _date);
                  if (mounted && date != null) setState(() => _date = date);
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _monthly
                            ? monthLabel(context, _date)
                            : MaterialLocalizations.of(
                                context,
                              ).formatCompactDate(_date),
                      ),
                      const Icon(Icons.expand_more, size: 17),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _monthly
                          ? context.l10n.monthlyTotal(
                              monthLabel(context, _date),
                            )
                          : context.l10n.dailyTotal(
                              MaterialLocalizations.of(
                                context,
                              ).formatCompactDate(_date),
                            ),
                      style: const TextStyle(color: muted),
                    ),
                  ),
                  const IconTile(
                    Icons.account_balance_wallet_outlined,
                    tint: cream,
                    size: 32,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  money(total),
                  style: figures.copyWith(fontSize: 31),
                ),
              ),
              const SizedBox(height: 11),
              BadgeText(
                limit == 0
                    ? context.l10n.noBudget
                    : difference >= 0
                    ? context.l10n.budgetLeft(money(difference))
                    : context.l10n.budgetOver(money(-difference)),
                color: difference < 0 && limit > 0 ? peach : sage,
                icon: difference < 0 && limit > 0
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline,
              ),
            ],
          ),
        ),
        SectionTitle(
          context.l10n.categoryBreakdown,
          trailing: Text(
            context.l10n.categoryCount(items.length),
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ),
        if (items.isEmpty) Panel(child: Text(context.l10n.emptySummary)),
        for (final item in items)
          _CategoryRow(
            category: item.key,
            expenses: item.value,
            total: total,
            period: period,
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.expenses,
    required this.total,
    required this.period,
  });
  final Category category;
  final List<Expense> expenses;
  final int total;
  final String period;

  @override
  Widget build(BuildContext context) {
    final amount = sumExpenses(expenses);
    final ratio = amount / total;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showSheet<void>(
          context,
          _CategoryDetail(category: category, period: period),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconTile(category.icon, tint: Color(category.tint)),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.label(context.l10n),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          money(amount),
                          style: figures.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: BudgetBar(
                            ratio: ratio,
                            color: category.tint == sage.toARGB32()
                                ? green
                                : terra,
                            label: category.label(context.l10n),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          NumberFormat.decimalPercentPattern(
                            locale: context.l10n.localeName,
                            decimalDigits: 1,
                          ).format(ratio),
                          style: const TextStyle(fontSize: 10, color: muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryDetail extends ConsumerWidget {
  const _CategoryDetail({required this.category, required this.period});

  final Category category;
  final String period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(expensesProvider);
    final expenses = (all.value ?? [])
        .where(
          (expense) =>
              expense.date.startsWith(period) &&
              Category.fromId(expense.categoryId) == category,
        )
        .toList();
    return SheetBody(
      children: [
        SheetTitle(category.label(context.l10n)),
        if (all.hasError)
          Text(context.l10n.categoryError)
        else if (expenses.isEmpty)
          Text(context.l10n.categoryEmpty)
        else ...[
          Text(
            money(sumExpenses(expenses)),
            textAlign: TextAlign.right,
            style: figures.copyWith(fontSize: 22, color: terra),
          ),
          for (final expense in expenses) ExpenseRow(expense, showDate: true),
        ],
      ],
    );
  }
}

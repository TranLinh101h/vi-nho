import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/localization.dart';
import '../../app/design.dart';

String monthLabel(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatMonthYear(date);

Future<DateTime?> pickMonth(BuildContext context, DateTime initial) =>
    showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthDialog(initial),
    );

class _MonthDialog extends StatefulWidget {
  const _MonthDialog(this.initial);
  final DateTime initial;
  @override
  State<_MonthDialog> createState() => _MonthDialogState();
}

class _MonthDialogState extends State<_MonthDialog> {
  late int _year = widget.initial.year;
  late int _month = widget.initial.month;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.selectMonthYear),
    content: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: context.l10n.previousYear,
                onPressed: _year <= 1900 ? null : () => setState(() => _year--),
                icon: const Icon(Icons.chevron_left),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDialog<int>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(context.l10n.selectYear),
                      content: SizedBox(
                        width: 300,
                        height: 270,
                        child: YearPicker(
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2200, 12, 31),
                          selectedDate: DateTime(_year),
                          onChanged: (date) =>
                              Navigator.pop(context, date.year),
                        ),
                      ),
                    ),
                  );
                  if (mounted && picked != null) setState(() => _year = picked);
                },
                child: Text('$_year', style: figures.copyWith(fontSize: 20)),
              ),
              IconButton(
                tooltip: context.l10n.nextYear,
                onPressed: _year >= 2200 ? null : () => setState(() => _year++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Wrap(
            spacing: 5,
            runSpacing: 2,
            children: [
              for (var month = 1; month <= 12; month++)
                ChoiceChip(
                  label: Text(
                    DateFormat.MMM(
                      context.l10n.localeName,
                    ).format(DateTime(_year, month)),
                  ),
                  selected: month == _month,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _month = month),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
        child: Text(context.l10n.select),
      ),
    ],
  );
}

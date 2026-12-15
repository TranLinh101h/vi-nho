import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../l10n/localization.dart';
import '../../app/design.dart';
import '../../core/categories.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../core/format.dart';
import '../../core/vnd_input_formatter.dart';
import '../receipts/parser.dart';
import '../receipts/receipt_files.dart';

int sumExpenses(Iterable<Expense> expenses) =>
    expenses.fold(0, (sum, expense) => sum + expense.amount);

Future<void> openExpenseEditor(
  BuildContext context, {
  required DateTime date,
  Expense? expense,
  bool scanning = false,
  XFile? recovered,
}) => showSheet<void>(
  context,
  ExpenseEditor(
    date: date,
    expense: expense,
    scanning: scanning,
    recovered: recovered,
  ),
);

class ExpenseRow extends StatelessWidget {
  const ExpenseRow(this.expense, {super.key, this.showDate = false});
  final Expense expense;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final category = Category.fromId(expense.categoryId);
    final created = expense.createdAt.toLocal();
    return ListTile(
      visualDensity: VisualDensity.compact,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: IconTile(category.icon, tint: Color(category.tint), size: 34),
      title: Text(
        expense.note.isEmpty
            ? category.label(context.l10n)
            : '${category.label(context.l10n)} • ${expense.note}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        showDate
            ? MaterialLocalizations.of(
                context,
              ).formatCompactDate(DateTime.parse(expense.date))
            : timeLabel(created),
        style: const TextStyle(color: muted, fontSize: 11),
      ),
      trailing: Text(
        money(expense.amount),
        textAlign: TextAlign.right,
        style: figures.copyWith(fontSize: 12),
      ),
      onTap: () => showSheet<void>(context, _ExpenseDetail(expense)),
    );
  }
}

class ExpenseEditor extends ConsumerStatefulWidget {
  const ExpenseEditor({
    super.key,
    required this.date,
    this.expense,
    this.scanning = false,
    this.recovered,
  });
  final DateTime date;
  final Expense? expense;
  final bool scanning;
  final XFile? recovered;
  @override
  ConsumerState<ExpenseEditor> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends ConsumerState<ExpenseEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;
  final _amountFocus = FocusNode();
  late DateTime _date;
  late Category _category;
  XFile? _file;
  Uint8List? _bytes;
  ReceiptResult? _receipt;
  bool _busy = false;
  bool _removed = false;
  String? _scanMessage;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _amount = TextEditingController(
      text: expense == null ? '' : number(expense.amount),
    );
    _note = TextEditingController(text: expense?.note);
    _date = widget.date;
    _category = Category.fromId(expense?.categoryId ?? Category.food.name);
    if (widget.recovered != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scan(recovered: widget.recovered),
      );
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  Future<void> _scan({ImageSource? source, XFile? recovered}) async {
    if (!mounted || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final image =
          recovered ??
          await ImagePicker().pickImage(
            source: source!,
            maxWidth: 2240,
            maxHeight: 3000,
            imageQuality: 90,
          );
      if (image == null || !mounted) return;
      if (await image.length() > ReceiptFiles.maxBytes) {
        if (mounted) showMessage(context, context.l10n.receiptTooLarge);
        return;
      }
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _file = image;
        _bytes = bytes;
        _receipt = null;
        _scanMessage = null;
        _removed = false;
      });
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final result = await recognizer.processImage(
          InputImage.fromFilePath(image.path),
        );
        final parsed = const VietnameseReceiptParser().parse(result.text);
        if (!mounted) return;
        setState(() {
          _receipt = parsed;
          if (parsed.amount case final amount?) _amount.text = number(amount);
          if (parsed.date case final date?) _date = date;
          if (parsed.category case final category?) _category = category;
        });
      } finally {
        await recognizer.close();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _scanMessage = context.l10n.receiptReadError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final db = ref.read(databaseProvider);
    final existing = widget.expense;
    setState(() => _busy = true);
    String? newImage;
    final oldImage = existing?.receiptImagePath;
    final amount = parseAmount(_amount.text)!;
    final note = _note.text.trim();
    final date = dateKey(_date);
    final category = _category.name;
    try {
      if (_file != null && _bytes != null) {
        newImage = await ReceiptFiles.persist(
          _bytes!,
          p.extension(_file!.name),
        );
      }
      final image = newImage ?? (_removed ? null : oldImage);
      await db.saveExpense(
        ExpensesCompanion.insert(
          amount: amount,
          categoryId: category,
          note: Value(note),
          date: date,
          createdAt: existing?.createdAt ?? DateTime.now(),
          receiptImagePath: Value(image),
        ),
        id: existing?.id,
      );
    } catch (_) {
      await ReceiptFiles.remove(newImage);
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, context.l10n.expenseSaveError);
      }
      return;
    }
    if (newImage != null || _removed) await ReceiptFiles.remove(oldImage);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final existingImage = widget.expense?.receiptImagePath;
    final hasImage = _bytes != null || (!_removed && existingImage != null);
    return PopScope(
      canPop: !_busy,
      child: Form(
        key: _form,
        child: SheetBody(
          children: [
            SheetTitle(
              widget.expense == null
                  ? context.l10n.addExpense
                  : context.l10n.editExpense,
            ),
            Row(
              children: [
                _mode(
                  context.l10n.manualEntry,
                  null,
                  () => _amountFocus.requestFocus(),
                  active: !widget.scanning && !hasImage,
                ),
                const SizedBox(width: 5),
                _mode(
                  context.l10n.takeReceipt,
                  Icons.photo_camera_outlined,
                  () => _scan(source: ImageSource.camera),
                  active: widget.scanning,
                ),
                const SizedBox(width: 5),
                _mode(
                  context.l10n.gallery,
                  Icons.photo_library_outlined,
                  () => _scan(source: ImageSource.gallery),
                ),
              ],
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              ),
            if (_scanMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _scanMessage!,
                  style: const TextStyle(color: terra, fontSize: 12),
                ),
              ),
            if (hasImage) ...[
              const SizedBox(height: 10),
              Panel(
                color: _receipt?.amount != null ? sage : cream,
                padding: const EdgeInsets.all(9),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _bytes != null
                          ? Image.memory(
                              _bytes!,
                              width: 47,
                              height: 58,
                              fit: BoxFit.cover,
                            )
                          : ReceiptPhoto(
                              name: existingImage!,
                              width: 47,
                              height: 58,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _receipt?.amount != null
                                ? context.l10n.scannedReceipt
                                : context.l10n.receiptPhoto,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            _receipt?.amount != null
                                ? '${money(_receipt!.amount!)}${_receipt?.category == null ? '' : ' • ${_receipt!.category!.label(context.l10n)}'}\n${context.l10n.reviewReceipt}'
                                : _receipt == null
                                ? context.l10n.reviewPhoto
                                : context.l10n.missingTotal,
                            style: const TextStyle(fontSize: 11, color: muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.removeReceipt,
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _file = null;
                              _bytes = null;
                              _receipt = null;
                              _removed = true;
                            }),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 5,
              runSpacing: 2,
              children: [
                for (final category in Category.values)
                  ChoiceChip(
                    label: Text(
                      category.label(context.l10n),
                      style: const TextStyle(fontSize: 11),
                    ),
                    avatar: Icon(category.icon, size: 15),
                    selected: _category == category,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _amount,
              focusNode: _amountFocus,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              inputFormatters: const [VndInputFormatter()],
              decoration: InputDecoration(
                labelText: context.l10n.amount,
                suffixText: '₫',
                prefixIcon: Icon(_category.icon),
              ),
              style: figures.copyWith(fontSize: 23, color: terra),
              validator: (value) => (parseAmount(value ?? '') ?? 0) <= 0
                  ? context.l10n.invalidAmount
                  : null,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              enabled: !_busy,
              maxLength: 250,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: context.l10n.note,
                prefixIcon: Icon(Icons.edit_note),
                counterText: '',
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () async {
                        final selected = await pickDate(context, _date);
                        if (mounted && selected != null) {
                          setState(() => _date = selected);
                        }
                      },
                icon: const Icon(Icons.calendar_today_outlined, size: 17),
                label: Text(
                  MaterialLocalizations.of(context).formatCompactDate(_date),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(context.l10n.saveExpense),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mode(
    String label,
    IconData? icon,
    VoidCallback onTap, {
    bool active = false,
  }) => Expanded(
    child: TextButton(
      onPressed: _busy ? null : onTap,
      style: TextButton.styleFrom(
        backgroundColor: active ? peach : cream,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        minimumSize: const Size(0, 44),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 14), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

class ReceiptPhoto extends StatelessWidget {
  const ReceiptPhoto({super.key, required this.name, this.width, this.height});
  final String name;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => FutureBuilder<File>(
    future: ReceiptFiles.resolve(name),
    builder: (context, snapshot) {
      Widget fallback() => SizedBox(
        width: width,
        height: height,
        child: const Icon(Icons.receipt_long, color: terra),
      );
      return snapshot.hasData
          ? Image.file(
              snapshot.data!,
              width: width,
              height: height,
              fit: width == null ? BoxFit.contain : BoxFit.cover,
              errorBuilder: (_, _, _) => fallback(),
            )
          : fallback();
    },
  );
}

class _ExpenseDetail extends ConsumerWidget {
  const _ExpenseDetail(this.expense);
  final Expense expense;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = Category.fromId(expense.categoryId);
    final date = DateTime.parse(expense.date);
    return SheetBody(
      children: [
        SheetTitle(context.l10n.expenseDetail),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconTile(category.icon, tint: Color(category.tint)),
          title: Text(
            category.label(context.l10n),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${MaterialLocalizations.of(context).formatCompactDate(date)} • ${timeLabel(expense.createdAt.toLocal())}',
          ),
        ),
        const SizedBox(height: 8),
        Panel(
          color: cream,
          child: Row(
            children: [
              Expanded(child: Text(context.l10n.amountSpent)),
              Text(
                money(expense.amount),
                style: figures.copyWith(color: terra, fontSize: 23),
              ),
            ],
          ),
        ),
        if (expense.note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('${context.l10n.note}\n${expense.note}'),
          ),
        if (expense.receiptImagePath case final image?)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 3),
            leading: ReceiptPhoto(name: image, width: 44, height: 48),
            title: Text(context.l10n.savedReceipt),
            trailing: const Icon(Icons.zoom_in),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                child: InteractiveViewer(child: ReceiptPhoto(name: image)),
              ),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () {
            final underlying = Navigator.of(context).context;
            Navigator.pop(context);
            openExpenseEditor(underlying, date: date, expense: expense);
          },
          icon: const Icon(Icons.edit_outlined),
          label: Text(context.l10n.edit),
        ),
        const SizedBox(height: 7),
        FilledButton.tonalIcon(
          onPressed: () async {
            final db = ref.read(databaseProvider);
            if (!await confirm(
              context,
              context.l10n.deleteExpenseQuestion,
              context.l10n.deleteExpenseInfo,
              context.l10n.delete,
            )) {
              return;
            }
            try {
              await db.removeExpense(expense.id);
              await ReceiptFiles.remove(expense.receiptImagePath);
              if (context.mounted) Navigator.pop(context);
            } catch (_) {
              if (context.mounted) {
                showMessage(context, context.l10n.deleteExpenseError);
              }
            }
          },
          icon: const Icon(Icons.delete_outline),
          label: Text(context.l10n.deleteExpense),
        ),
      ],
    );
  }
}

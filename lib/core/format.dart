import 'package:intl/intl.dart';

const maxAmount = 999999999999;
final _number = NumberFormat.decimalPattern('vi_VN');
String number(int amount) => _number.format(amount);
String money(int amount) => '${number(amount)} ₫';
String dateLabel(DateTime date) =>
    DateFormat('dd/MM/yyyy', 'en_US').format(date);
String timeLabel(DateTime date) => DateFormat('HH:mm', 'en_US').format(date);
String dateKey(DateTime date) => DateFormat('yyyy-MM-dd', 'en_US').format(date);
DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime? parseDateKey(String key) {
  try {
    return DateFormat('yyyy-MM-dd', 'en_US').parseStrict(key);
  } on FormatException {
    return null;
  }
}

int? parseAmount(String value) {
  final cleaned = value.replaceAll(RegExp(r'[.\s,₫]'), '');
  final amount = int.tryParse(cleaned);
  return amount != null && amount >= 0 && amount <= maxAmount ? amount : null;
}

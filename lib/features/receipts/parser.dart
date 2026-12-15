import 'package:diacritic/diacritic.dart';
import '../../core/categories.dart';
import '../../core/format.dart';

class ReceiptResult {
  const ReceiptResult({this.amount, this.date, this.category});
  final int? amount;
  final DateTime? date;
  final Category? category;
}

class VietnameseReceiptParser {
  const VietnameseReceiptParser();

  static final _date = RegExp(r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{4})\b');
  static final _time = RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b');
  static final _money = RegExp(
    r'(?<![\d.,+/\-])(?:\d{1,3}(?:[., ]\d{3})+(?:[.,]0{1,2})?|\d+[.,]\d{1,2}(?=\s*k)|\d+)(?:\s*(?:vnd|vnđ|đ|₫|k)\b|\s*₫)?(?![\d.,/\-])',
    caseSensitive: false,
  );
  static final _excluded = RegExp(
    r'tien\s+(?:khach|thoi|tra lai|dua|mat\s+(?:khach|dua))|khach\s+(?:dua|tra)|thoi lai|tien du|change|cash tendered|giam gia|discount|sub\s*total|tam tinh|chua (?:vat|thue)|dien thoai|hotline|\bsdt\b|ma (?:hoa don|giao dich)|invoice (?:no|id)|ma so thue',
  );
  static final _labels = <(RegExp, int)>[
    (
      RegExp(
        r'\b(?:tong (?:(?:so )?tien (?:phai )?)?(?:thanh toan|t\.?\s*toan)|tong (?:so )?tien phai tra|(?:can|phai) thanh toan|grand total|amount due|total due)\b',
      ),
      50,
    ),
    (RegExp(r'\b(?:tong cong|tong (?:so )?tien|total)\b'), 40),
    (RegExp(r'\bthanh toan\b'), 35),
    (RegExp(r'\bthanh tien\b'), 20),
  ];

  ReceiptResult parse(String text) {
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    int? amount;
    var bestScore = 0;
    DateTime? date;
    var dateScore = -1;
    for (var index = 0; index < lines.length; index++) {
      final line = _normalize(lines[index]);
      final priority =
          RegExp(
            r'ngay (?:lap|hoa don|mua|ban)|invoice date|\bngay\b|\bdate\b',
          ).hasMatch(line)
          ? 1
          : 0;
      if (priority > dateScore) {
        for (final match in _date.allMatches(line)) {
          final key =
              '${match[3]}-${match[2]!.padLeft(2, '0')}-${match[1]!.padLeft(2, '0')}';
          final parsed = parseDateKey(key);
          if (parsed != null && parsed.year >= 1900 && parsed.year <= 2200) {
            date = parsed;
            dateScore = priority;
            break;
          }
        }
      }
      if (_excluded.hasMatch(line)) continue;
      for (final (pattern, score) in _labels) {
        final label = pattern.firstMatch(line);
        if (label == null || score < bestScore) continue;
        var candidate = _lineAmount(line.substring(label.end));
        if (candidate == null && index + 1 < lines.length) {
          final next = _normalize(lines[index + 1]);
          if (RegExp(
            r'^[:\s]*\d+[\d., \t]*(?:k|vnd|đ|₫)?\s*$',
          ).hasMatch(next)) {
            candidate = _lineAmount(next);
          }
        }
        if (candidate != null) {
          amount = candidate;
          bestScore = score;
          break;
        }
      }
    }
    return ReceiptResult(
      amount: amount,
      date: date,
      category: _category(lines),
    );
  }

  int? _lineAmount(String line) {
    final value = _date.stringMatch(line) == null
        ? line
        : line.replaceAll(_date, ' ');
    int? result;
    for (final match in _money.allMatches(value.replaceAll(_time, ' '))) {
      final raw = match[0]!.trim();
      // A contiguous number with a leading zero can be a phone number.
      if (RegExp(r'^0\d{8,10}\b').hasMatch(raw)) continue;
      final digits = raw.replaceAll(RegExp(r'[^\d.,]'), '');
      var amount = raw.endsWith('k')
          ? ((double.tryParse(digits.replaceAll(',', '.')) ?? 0) * 1000).round()
          : _wholeVnd(digits);
      if (amount != null && amount > 0 && amount <= maxAmount) result = amount;
    }
    return result;
  }

  int? _wholeVnd(String digits) {
    final parts = digits.split(RegExp(r'[.,]'));
    if (parts.length > 1 && parts.last.length < 3) {
      if (parts.last.contains(RegExp(r'[1-9]'))) return null;
      parts.removeLast();
    }
    return int.tryParse(parts.join());
  }

  Category? _category(List<String> lines) {
    const keywords = <Category, String>{
      Category.health: r'long chau|pharmacity|nha thuoc',
      Category.transport: r'grab(?:car|bike)?|xanh sm|petrolimex',
      Category.bills: r'dien luc|hoa don (?:tien )?nuoc|cap nuoc|fpt|viettel',
      Category.shopping:
          r'winmart|vincommerce|shopee|sieu thi|co\.?op\s*mart|saigon co\.?op|minimart',
      Category.food: r'highlands|phuc long|pho|com|bun|circle\s*k',
    };
    for (final line in lines.take(15)) {
      final value = _normalize(line);
      if (value == 'nuoc') return Category.bills;
      for (final entry in keywords.entries) {
        if (RegExp('\\b(?:${entry.value})\\b').hasMatch(value)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  String _normalize(String value) => removeDiacritics(
    value.toLowerCase(),
  ).replaceAll(RegExp(r'[^\S\r\n]+'), ' ');
}

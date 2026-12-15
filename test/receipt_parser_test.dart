import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/core/categories.dart';
import 'package:so_cun/features/receipts/parser.dart';

void main() {
  const parser = VietnameseReceiptParser();

  // Public MC-OCR (RIVF 2021) annotations. Only seller, public receipt date,
  // and total fields are used, with OCR blocks joined into lines.
  // https://github.com/ndcuong91/MC_OCR/blob/master/mc_ocr/data/mcocr_train_df.csv
  final realReceipts = [
    (
      '145013ddcph',
      'MINIMART ANAN\nNgày: 11/08/2020 08:06\nTổng tiền:\n74,000',
      74000,
      DateTime(2020, 8, 11),
      Category.shopping,
    ),
    (
      '145013fxcgs',
      'VinCommerce\nNgày bán: 15/08/2020 11:41\nTỔNG TIỀN PHẢI T.TOÁN\n30.900',
      30900,
      DateTime(2020, 8, 15),
      Category.shopping,
    ),
    (
      '145013tmibr',
      'co.op mart\n21/05/2020\nTong so tien thanh toan:\n16,200.00',
      16200,
      DateTime(2020, 5, 21),
      Category.shopping,
    ),
    (
      '145013kgypr',
      'VinCommerce\n14/08/2020\nTỔNG TIỀN PHẢI T.TOÁN\n20.900',
      20900,
      DateTime(2020, 8, 14),
      Category.shopping,
    ),
    (
      '145013qxxxo',
      'MINIMART ANAN\n11/08/2020\nTổng tiền\n23,000',
      23000,
      DateTime(2020, 8, 11),
      Category.shopping,
    ),
    (
      '145013eknsk',
      'Saigon Co.op\n19/09/2019\nTong so tien thanh toan: 36,490.00',
      36490,
      DateTime(2019, 9, 19),
      Category.shopping,
    ),
    (
      '145013jechb',
      'VinCommerce\n14/08/2020\nTỔNG TIỀN PHẢI T.TOÁN\n322.800',
      322800,
      DateTime(2020, 8, 14),
      Category.shopping,
    ),
    (
      '145013fskld',
      'Pharmacity\n1/6/2020\nTổng tiền sau KH:\n45,280',
      45280,
      DateTime(2020, 6, 1),
      Category.health,
    ),
    (
      '145013mfogg',
      'SIÊU THỊ MINH LOAN\n01/08/2020\nTổng tiền (VND)\n168,500',
      168500,
      DateTime(2020, 8, 1),
      Category.shopping,
    ),
    (
      '145014mjhvf',
      'SIÊU THỊ BÁCH HOÁ TỔNG HỢP\n09/08/2020\nTổng tiền đã gồm VAT:\n96.000',
      96000,
      DateTime(2020, 8, 9),
      Category.shopping,
    ),
    (
      '145014msalk',
      'CƠM GÀ BẢO NGỌC\n11/08/2020\nTỔNG TIỀN PHẢI T.TOÁN\n1,475,000',
      1475000,
      DateTime(2020, 8, 11),
      Category.food,
    ),
  ];
  for (final (id, text, amount, date, category) in realReceipts) {
    test('Hóa đơn MC-OCR $id', () {
      final parsed = parser.parse(text);
      expect(parsed.amount, amount);
      expect(parsed.date, date);
      expect(parsed.category, category);
    });
  }

  test('ưu tiên tổng thanh toán và bỏ qua tiền thối, mã, điện thoại', () {
    final parsed = parser.parse('''
HIGHLANDS COFFEE
Mã hóa đơn 120000
Hotline 0901234567
Thành tiền 98.000
Tổng cộng 120,000đ
GRAND TOTAL 125.000 ₫
Tiền khách đưa 200.000
Tiền thối 75.000
Ngày 12-11-2026 08:15
''');
    expect(parsed.amount, 125000);
    expect(parsed.date, DateTime(2026, 11, 12));
    expect(parsed.category, Category.food);
  });

  test('tiền viết tắt, tiêu đề và giá nằm trên hai dòng', () {
    expect(parser.parse('GrabBike\nThanh toán:\n65k').amount, 65000);
    expect(parser.parse('Phúc Long\nTotal 65,5k').amount, 65500);
  });

  test('chuẩn hóa thành tiền, tiền có dấu cách và nhóm hàng', () {
    expect(parser.parse('Xanh SM\nThành tiền 120 000').amount, 120000);
    expect(parser.parse('Điện lực\nTotal 120,000đ').category, Category.bills);
    expect(parser.parse('Viettel\nTotal 120,000đ').category, Category.bills);
    expect(
      parser.parse('Grab\nThành tiền 120.000').category,
      Category.transport,
    );
    expect(
      parser.parse('Nhà thuốc Long Châu\nTotal 120.000').category,
      Category.health,
    );
    expect(parser.parse('Circle K\nTotal 120.000').category, Category.food);
    expect(parser.parse('WinMart\nTotal 120.000').category, Category.shopping);
  });

  test('không suy diễn từ ngày sai, số điện thoại hoặc tiền khách đưa', () {
    final parsed = parser.parse('''
Ngày 31/02/2026
Mã hóa đơn: 830005
SĐT 0912345678
Thanh toán 0912345678
Tiền mặt khách đưa 200000
Tiền trả lại 75000
Subtotal 100000
''');
    expect(parsed.amount, isNull);
    expect(parsed.date, isNull);
    expect(parsed.category, isNull);
  });

  test('ưu tiên ngày giao dịch có nhãn', () {
    expect(
      parser.parse('24/09/2026\nNgày hóa đơn 25/09/2026\nTotal 180.000').date,
      DateTime(2026, 9, 25),
    );
  });
}

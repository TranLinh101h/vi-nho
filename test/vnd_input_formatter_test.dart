import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:so_cun/core/vnd_input_formatter.dart';

void main() {
  const formatter = VndInputFormatter();

  TextEditingValue value(String text, [int? caret]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: caret ?? text.length),
  );

  test('thêm dấu chấm trực tiếp khi nhập số', () {
    expect(
      formatter.formatEditUpdate(value('185.000'), value('185.0000')),
      value('1.850.000'),
    );
    expect(
      formatter.formatEditUpdate(value('999'), value('9999')),
      value('9.999'),
    );
  });

  test('chuẩn hóa tiền được dán và giữ giá trị 0', () {
    expect(
      formatter.formatEditUpdate(value(''), value('001,250,000 ₫')),
      value('1.250.000'),
    );
    expect(formatter.formatEditUpdate(value('0'), value('00')), value('0'));
    expect(formatter.formatEditUpdate(value('0'), value('')), value(''));
  });

  test('giữ con trỏ theo chữ số khi sửa ở giữa', () {
    expect(
      formatter.formatEditUpdate(value('12.345', 2), value('129.345', 3)),
      value('129.345', 3),
    );
  });

  test('backspace hoặc delete cạnh dấu chấm xóa được chữ số', () {
    expect(
      formatter.formatEditUpdate(value('12.345', 3), value('12345', 2)),
      value('1.345', 1),
    );
    expect(
      formatter.formatEditUpdate(value('12.345', 2), value('12345', 2)),
      value('1.245', 3),
    );
  });

  test('giữ nguyên giá trị nếu thêm chữ số vượt giới hạn', () {
    final maximum = value('999.999.999.999');
    expect(
      formatter.formatEditUpdate(maximum, value('999.999.999.9999')),
      maximum,
    );
  });
}

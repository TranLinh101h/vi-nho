import 'package:flutter/services.dart';

import 'format.dart';

class VndInputFormatter extends TextInputFormatter {
  const VndInputFormatter();

  static final _nonDigit = RegExp(r'[^0-9]');
  static final _leadingZeros = RegExp(r'^0+(?=[0-9])');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

    var digits = newValue.text.replaceAll(_nonDigit, '');
    final selection = newValue.selection;
    final editOffset = selection.baseOffset;
    var removedDigit = -1;
    if (selection.isValid &&
        selection.isCollapsed &&
        oldValue.selection.isValid &&
        oldValue.selection.isCollapsed &&
        oldValue.text.length == newValue.text.length + 1 &&
        editOffset < oldValue.text.length &&
        oldValue.text[editOffset] == '.' &&
        oldValue.text.replaceRange(editOffset, editOffset + 1, '') ==
            newValue.text) {
      // Treat deleting a separator as deleting the adjacent digit.
      final digitsBefore = _digitsBefore(newValue.text, editOffset);
      final isBackspace = oldValue.selection.baseOffset > editOffset;
      removedDigit = digitsBefore - (isBackspace ? 1 : 0);
      if (removedDigit >= 0 && removedDigit < digits.length) {
        digits = digits.replaceRange(removedDigit, removedDigit + 1, '');
      } else {
        removedDigit = -1;
      }
    }

    final leadingZeros = _leadingZeros.firstMatch(digits)?.end ?? 0;
    digits = digits.substring(leadingZeros);
    final amount = digits.isEmpty ? null : parseAmount(digits);
    if (digits.isNotEmpty && amount == null) return oldValue;
    final formatted = amount == null ? '' : number(amount);

    int offsetAfterFormatting(int offset) {
      if (offset < 0) return formatted.length;
      var digitCount = _digitsBefore(newValue.text, offset);
      if (removedDigit >= 0 && removedDigit < digitCount) digitCount--;
      digitCount -= leadingZeros;
      if (digitCount <= 0) return 0;
      for (var index = 0; index < formatted.length; index++) {
        if (formatted[index] != '.' && --digitCount == 0) return index + 1;
      }
      return formatted.length;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: offsetAfterFormatting(selection.baseOffset),
        extentOffset: offsetAfterFormatting(selection.extentOffset),
        affinity: selection.affinity,
        isDirectional: selection.isDirectional,
      ),
    );
  }

  static int _digitsBefore(String text, int offset) => text
      .substring(0, offset.clamp(0, text.length))
      .replaceAll(_nonDigit, '')
      .length;
}

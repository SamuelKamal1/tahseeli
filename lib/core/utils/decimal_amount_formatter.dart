import 'package:flutter/services.dart';

/// Allows up to 9 whole digits and 2 decimals. Rejects any edit that breaks that.
class DecimalAmountFormatter extends TextInputFormatter {
  static final _pattern = RegExp(r'^\d{0,9}(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _pattern.hasMatch(newValue.text) ? newValue : oldValue;
  }
}

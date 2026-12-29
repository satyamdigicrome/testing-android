import 'package:flutter/services.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';

/// Writes a typed amount of toman in Persian digits, in groups of three.
class WalletAmountFormatter extends TextInputFormatter {
  const WalletAmountFormatter();

  static const _maxDigits = 12;

  /// The toman written in [text], or 0.
  static int parse(String text) =>
      int.tryParse(
        AppStrings.latinDigits(text).replaceAll(RegExp('[^0-9]'), ''),
      ) ??
      0;

  static String format(int toman) =>
      toman == 0 ? '' : DashboardStrings.toman(toman * 10);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final toman = parse(newValue.text);
    if ('$toman'.length > _maxDigits) return oldValue;
    final text = format(toman);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

import 'package:hywork/core/localization/strings/wallet_strings.dart';

String _two(int value) => value.toString().padLeft(2, '0');

/// The day of a transaction. A date is Gregorian, which the app writes with
/// English digits, so it comes with [isDate] set.
({String text, bool isDate}) walletDay(DateTime date, {DateTime? now}) {
  final local = date.toLocal();
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  return switch (days) {
    0 => (text: WalletStrings.today, isDate: false),
    1 => (text: WalletStrings.yesterday, isDate: false),
    _ => (
      text: '${local.year}/${_two(local.month)}/${_two(local.day)}',
      isDate: true,
    ),
  };
}

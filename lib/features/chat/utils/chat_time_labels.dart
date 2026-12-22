import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';

String _two(int value) => value.toString().padLeft(2, '0');

String chatClock(DateTime time) {
  final local = time.toLocal();
  return AppStrings.persianDigits('${_two(local.hour)}:${_two(local.minute)}');
}

/// The heading above messages. A date is Gregorian, which the app writes with
/// English digits, so it comes with [isDate] set.
({String text, bool isDate}) chatTimeHeading(DateTime time, {DateTime? now}) {
  final local = time.toLocal();
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  final clock = chatClock(time);
  if (days == 0) return (text: '${ChatStrings.today} $clock', isDate: false);
  if (days == 1) {
    return (text: '${ChatStrings.yesterday} $clock', isDate: false);
  }
  if (days > 1 && days < 7) {
    final weekday = ChatStrings.weekdays[local.weekday - 1];
    return (text: '$weekday $clock', isDate: false);
  }
  return (
    text:
        '${local.year}/${_two(local.month)}/${_two(local.day)}  '
        '${_two(local.hour)}:${_two(local.minute)}',
    isDate: true,
  );
}

/// How long ago a chat's last message came, as the chat list shows it.
String chatAge(DateTime time, {DateTime? now}) {
  final age = (now ?? DateTime.now()).difference(time);
  if (age.inMinutes < 1) return ChatStrings.now;
  if (age.inHours < 1) return ChatStrings.minutes(age.inMinutes);
  if (age.inDays < 1) return ChatStrings.hours(age.inHours);
  if (age.inDays < 7) return ChatStrings.days(age.inDays);
  return ChatStrings.weeks(age.inDays ~/ 7);
}

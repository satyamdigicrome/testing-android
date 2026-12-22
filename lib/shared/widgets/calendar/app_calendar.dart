import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

String formatSolarDate(DateTime date) {
  final jalali = Jalali.fromDateTime(date);
  return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}';
}

/// 24-hour clock time, so no English AM/PM appears beside Persian text.
String formatClockTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

class AppCalendar extends StatefulWidget {
  const AppCalendar({
    super.key,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
  });

  final DateTime selectedDate, firstDate, lastDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  State<AppCalendar> createState() => _AppCalendarState();
}

class _AppCalendarState extends State<AppCalendar> {
  final _solar = ValueNotifier(true);
  late final _selected = ValueNotifier(widget.selectedDate);

  @override
  void didUpdateWidget(covariant AppCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!DateUtils.isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      _selected.value = widget.selectedDate;
    }
  }

  @override
  void dispose() {
    _solar.dispose();
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: _solar,
      builder: (context, solar, _) => ValueListenableBuilder<DateTime>(
        valueListenable: _selected,
        builder: (context, selected, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('شمسی')),
                ButtonSegment(value: false, label: Text('میلادی')),
              ],
              selected: {solar},
              onSelectionChanged: (value) => _solar.value = value.single,
            ),
            if (solar)
              Localizations.override(
                context: context,
                locale: const Locale('fa', 'IR'),
                delegates: const [PersianMaterialLocalizations.delegate],
                child: PersianCalendarDatePicker(
                  initialDate: Jalali.fromDateTime(selected),
                  firstDate: Jalali.fromDateTime(widget.firstDate),
                  lastDate: Jalali.fromDateTime(widget.lastDate),
                  onDateChanged: (date) => _changeDate(date.toDateTime()),
                ),
              )
            else
              Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          fontFamily: AppTextStyles.latinDigitsFontFamily,
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: theme.colorScheme.surface,
          headerBackgroundColor: theme.colorScheme.surfaceContainerLow,
          headerForegroundColor: theme.colorScheme.onSurface,
          dividerColor: theme.colorScheme.outlineVariant,
        ),
      ),
                child: CalendarDatePicker(
                  initialDate: selected,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  onDateChanged: _changeDate,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _changeDate(DateTime date) {
    _selected.value = date;
    widget.onDateChanged(date);
  }
}

Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  var selected = initialDate;
  return showDialog<DateTime>(
    context: context,
    builder: (context) => AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: AppCalendar(
            selectedDate: selected,
            firstDate: firstDate,
            lastDate: lastDate,
            onDateChanged: (date) => selected = date,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, selected),
          child: const Text(AppStrings.done),
        ),
      ],
    ),
  );
}

/// Time picker in Persian, whatever locale the app itself runs in.
Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) => showTimePicker(
  context: context,
  initialTime: initialTime,
  cancelText: AppStrings.cancel,
  confirmText: AppStrings.done,
  builder: (context, child) => Localizations.override(
    context: context,
    locale: const Locale('fa', 'IR'),
    child: Theme(
      data: Theme.of(context).copyWith(
        timePickerTheme: TimePickerThemeData(
          backgroundColor: Theme.of(context).colorScheme.surface,
          dialBackgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          dialTextStyle: AppTextStyles.bodyEmphasis.copyWith(fontSize: 24),
          hourMinuteTextStyle: AppTextStyles.bodyEmphasis.copyWith(
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
          dayPeriodTextStyle: AppTextStyles.labelEmphasis,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
      ),
      child: Directionality(textDirection: TextDirection.ltr, child: child!),
    ),
  ),
);

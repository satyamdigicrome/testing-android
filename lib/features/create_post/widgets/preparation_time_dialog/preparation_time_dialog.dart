import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/create_post/models/preparation_time.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';

/// Asks for the preparation time. A typed number of days counts however the
/// sheet is closed; null when nothing was changed.
Future<PreparationTime?> showPreparationTimeSheet(
  BuildContext context,
  PreparationTime? selected,
) async {
  PreparationTime? typed;
  final chosen = await showPostDialog<PreparationTime>(
    context,
    PreparationTimeDialog(
      selected: selected ?? PreparationTime.none,
      onTyped: (value) => typed = value,
    ),
  );
  return chosen ?? typed;
}

class PreparationTimeDialog extends StatefulWidget {
  const PreparationTimeDialog({
    super.key,
    required this.selected,
    required this.onTyped,
  });

  final PreparationTime selected;
  final ValueChanged<PreparationTime> onTyped;

  @override
  State<PreparationTimeDialog> createState() => _PreparationTimeDialogState();
}

class _PreparationTimeDialogState extends State<PreparationTimeDialog> {
  late final _field = TextEditingController(
    text: _DaysFormatter.textFor(widget.selected.days),
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  PreparationTime get _value =>
      PreparationTime(_DaysFormatter.daysIn(_field.text));

  @override
  Widget build(BuildContext context) => PostDialog(
    title: CreatePostStrings.preparationTime,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _field,
          hint: CreatePostStrings.preparationDaysHint,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: const [_DaysFormatter()],
          onChanged: (_) => widget.onTyped(_value),
          onSubmitted: (_) => Navigator.of(context).pop(_value),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            CreatePostStrings.preparationHelp,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.helper.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ListenableBuilder(
          listenable: _field,
          builder: (context, _) => Column(
            spacing: 10,
            children: [
              for (var i = 0; i < PreparationTime.choices.length; i += 4)
                Row(
                  textDirection: TextDirection.rtl,
                  spacing: 10,
                  children: [
                    for (final choice
                        in PreparationTime.choices.skip(i).take(4))
                      Expanded(
                        child: _DaysBox(
                          label: choice == PreparationTime.none
                              ? CreatePostStrings.noPreparation
                              : CreatePostStrings.preparationLabel(choice.days),
                          selected: choice == _value,
                          onTap: () => Navigator.of(context).pop(choice),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    ),
  );
}

class _DaysBox extends StatelessWidget {
  const _DaysBox({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.surfaceContainerHighest : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.fieldBorderRadius,
          side: selected
              ? BorderSide(color: colors.onSurface)
              : BorderSide(color: colors.outline, width: .8),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Center(
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.labelMedium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the word for "days" after the number while it is typed.
class _DaysFormatter extends TextInputFormatter {
  const _DaysFormatter();

  static final _notDigit = RegExp(r'\D');

  static String _digits(String text) =>
      AppStrings.latinDigits(text).replaceAll(_notDigit, '');

  static int? daysIn(String text) =>
      text == textFor(0) ? 0 : int.tryParse(_digits(text));

  static String textFor(int? days) =>
      days == null ? '' : CreatePostStrings.preparationLabel(days);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = _digits(newValue.text);
    // Deleting a letter of the word takes the last digit with it.
    if (newValue.text.length < oldValue.text.length &&
        digits.isNotEmpty &&
        digits == _digits(oldValue.text)) {
      digits = digits.substring(0, digits.length - 1);
    }
    final days = int.tryParse(digits);
    if (days != null && days > PreparationTime.maxDays) return oldValue;
    final text = textFor(days);
    final end = days == null || days == 0 ? text.length : '$days'.length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: end),
    );
  }
}

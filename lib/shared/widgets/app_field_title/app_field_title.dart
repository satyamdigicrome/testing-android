import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class AppFieldTitle extends StatelessWidget {
  const AppFieldTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
    child: Text(
      text,
      textAlign: TextAlign.right,
      textDirection: typingDirectionOf(text),
      style: AppTextStyles.labelMedium.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class AppTitledField extends StatelessWidget {
  const AppTitledField({
    super.key,
    required this.title,
    required this.child,
    this.direction,
  });

  final String title;
  final Widget child;

  final TextDirection? direction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppFieldTitle(title),
      if (direction == null)
        child
      else
        Directionality(textDirection: direction!, child: child),
    ],
  );
}

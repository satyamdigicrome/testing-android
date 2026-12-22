import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'app_button_loader.dart';

enum AppButtonVariant { primary, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = true,
    this.height = 48,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;

  final AppButtonVariant variant;

  final bool isLoading;
  final bool isExpanded;

  final double height;
  final Widget? icon;

  /// A red [AppButtonVariant.primary] button, for deleting.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final contentColor = variant != AppButtonVariant.primary
        ? colors.onSurface
        : destructive
        ? AppColors.white
        : colors.onPrimary;

    final action = isLoading ? null : onPressed;

    // While loading, the ring takes the label's place in the middle. The label
    // stays laid out, so the button keeps its size.
    const fade = Duration(milliseconds: 180);
    final Widget content = Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          opacity: isLoading ? 0 : 1,
          duration: fade,
          alwaysIncludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ?icon,
              if (icon != null) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  textDirection: typingDirectionOf(label),
                ),
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: AnimatedSwitcher(
              duration: fade,
              child: isLoading
                  ? AppButtonLoader(color: contentColor)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );

    final Widget button;

    switch (variant) {
      case AppButtonVariant.primary:
        button = ElevatedButton(
          onPressed: action,
          style: destructive
              ? const ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    AppColors.destructive,
                  ),
                  foregroundColor: WidgetStatePropertyAll(AppColors.white),
                )
              : null,
          child: content,
        );

      case AppButtonVariant.outlined:
        button = OutlinedButton(onPressed: action, child: content);

      case AppButtonVariant.text:
        button = TextButton(onPressed: action, child: content);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: SizedBox(
        width: isExpanded ? double.infinity : null,
        child: button,
      ),
    );
  }
}

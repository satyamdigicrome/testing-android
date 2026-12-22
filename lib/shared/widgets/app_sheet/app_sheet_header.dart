import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The short gray bar at the top of a bottom sheet, as on Instagram.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Center(
      child: Container(
        width: 32,
        height: 3,
        decoration: BoxDecoration(
          color: AppTheme.sheetHandleColor(Theme.of(context).brightness),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );
}

/// The top of a bottom sheet as on Instagram: the handle, then the title in
/// the middle.
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({super.key, this.title, this.textDirection, this.color});

  final String? title;
  final TextDirection? textDirection;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSheetHandle(),
        if (title != null && title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              title,
              textAlign: TextAlign.center,
              textDirection: textDirection ?? typingDirectionOf(title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sheetTitle.copyWith(color: color),
            ),
          ),
        const SizedBox(height: 18),
      ],
    );
  }
}

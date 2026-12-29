import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// One category in the bar of [ProfileCategoryChips]: plain text, or a filled
/// pill when it is the one being shown.
class ProfileCategoryChip extends StatelessWidget {
  const ProfileCategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.count,
  });

  static const _change = Duration(milliseconds: 220);

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final int? count;

  void _select(BuildContext context) {
    onTap!();
    final chip = context.findRenderObject();
    if (chip == null) return;
    // Moves only the bar; Scrollable.ensureVisible would move the page too.
    Scrollable.maybeOf(context, axis: Axis.horizontal)?.position.ensureVisible(
      chip,
      alignment: .5,
      duration: _change,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: onTap != null,
      selected: isSelected,
      value: count?.toString(),
      child: InkWell(
        onTap: onTap == null ? null : () => _select(context),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AnimatedContainer(
            duration: _change,
            curve: Curves.easeOut,
            constraints: const BoxConstraints(
              minHeight: 36,
              minWidth: 44,
              maxWidth: 240,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: colors.primary.withValues(alpha: isSelected ? 1 : 0),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedDefaultTextStyle(
                duration: _change,
                style: AppTextStyles.body.copyWith(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 14,
                  fontWeight: AppTextStyles.semiBold,
                  height: 1.4,
                  color: isSelected ? colors.onPrimary : colors.onSurface,
                ),
                child: Text(
                  label,
                  textDirection: typingDirectionOf(label),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

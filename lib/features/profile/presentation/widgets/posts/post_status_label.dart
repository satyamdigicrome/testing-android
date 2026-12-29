import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// A decision of the admin that the owner of a post has to act on, on their own
/// cards. A post that waits for approval has no label and looks like any other.
class PostStatusLabel extends StatelessWidget {
  const PostStatusLabel._(
    this.text,
    this.scale, {
    required this.needsChanges,
  });

  /// The label for [status], or null when there is nothing to tell.
  static PostStatusLabel? of(Object? status, {double scale = 1}) {
    final text = status is String ? ProfilePostStrings.status(status) : null;
    if (text == null) return null;
    return PostStatusLabel._(
      text,
      scale,
      needsChanges: status == 'changes_requested',
    );
  }

  final String text;
  final bool needsChanges;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.profileCardStock;
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Container(
          width: 7 * scale,
          height: 7 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: needsChanges
                ? AppColors.walletPending
                : AppColors.destructive,
          ),
        ),
        SizedBox(width: 5 * scale),
        Expanded(
          child: Text(
            text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              fontSize: style.fontSize! * scale,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

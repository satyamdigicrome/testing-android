import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class ReviewStars extends StatelessWidget {
  const ReviewStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.emptyColor,
    this.onChanged,
  });

  final double rating;
  final double size;
  final Color? emptyColor;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFFFB400);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onChanged == null ? null : () => onChanged!(star),
              child: Padding(
                padding: EdgeInsets.all(onChanged == null ? 1 : 4),
                child: AppIcon(
                  rating >= star
                      ? AppIcons.starFilled
                      : rating >= star - 0.5
                      ? AppIcons.starHalf
                      : AppIcons.star,
                  size: size,
                  color: rating >= star - 0.5 ? color : emptyColor ?? color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

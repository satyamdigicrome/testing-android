import 'package:flutter/material.dart';

class ReviewStars extends StatelessWidget {
  const ReviewStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.onChanged,
  });

  final double rating;
  final double size;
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
                child: Icon(
                  rating >= star
                      ? Icons.star_rounded
                      : rating >= star - 0.5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
                  size: size,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

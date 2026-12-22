import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_images/profile_image_provider.dart';

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.image, required this.size});

  final String? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final provider = profileImageProvider(image);
    final placeholder = Center(
      child: AppIcon(AppIcons.profile, size: size * .6),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: provider == null
          ? placeholder
          : Image(
              image: provider,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

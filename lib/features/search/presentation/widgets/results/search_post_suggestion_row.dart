import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class SearchPostSuggestionRow extends StatelessWidget {
  const SearchPostSuggestionRow({
    super.key,
    required this.text,
    required this.onTap,
  });

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.outlineVariant, width: 1.5),
              ),
              child: const Center(child: AppIcon(AppIcons.search, size: 16)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                SearchStrings.display(text),
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

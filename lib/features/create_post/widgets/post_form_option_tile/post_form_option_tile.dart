import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class PostFormOptionTile extends StatelessWidget {
  const PostFormOptionTile({
    super.key,
    required this.label,
    this.title,
    this.onTap,
    this.value,
    this.trailing,
    this.footer,
    this.hasError = false,
  });

  /// Placeholder text inside the tile (greyed until a [value] is chosen).
  final String label;

  /// Title shown above the tile, like the titles above text fields.
  final String? title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? footer;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    if (heading == null) return _tile(context);
    return AppTitledField(title: heading, child: _tile(context));
  }

  Widget _tile(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = value?.isNotEmpty == true;
    final showValueUnderLabel = footer == null && hasValue;
    // With a title above, the chosen value replaces the placeholder.
    final valueOnly = title != null && showValueUnderLabel;
    final labelColor = title == null && (showValueUnderLabel || footer != null)
        ? null
        : colors.onSurface.withValues(alpha: .35);

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: hasError ? colors.error : colors.outline,
              width: 0.8,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          valueOnly ? value! : label,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: valueOnly ? null : labelColor,
                          ),
                        ),
                        if (showValueUnderLabel && !valueOnly) ...[
                          const SizedBox(height: 2),
                          Text(
                            value!,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const AppIcon(AppIcons.back, size: 18),
                  if (trailing != null) ...[
                    const SizedBox(width: 6),
                    trailing!,
                  ],
                ],
              ),
              if (footer != null) ...[const SizedBox(height: 10), footer!],
            ],
          ),
        ),
      ),
    );
  }
}

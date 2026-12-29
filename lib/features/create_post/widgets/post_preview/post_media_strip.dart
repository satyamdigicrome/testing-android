import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The bottom row: the chosen items small, a square to add more, and going on.
class PostMediaStrip extends StatelessWidget {
  const PostMediaStrip({
    super.key,
    required this.items,
    required this.current,
    required this.preparing,
    required this.onShow,
    required this.onAdd,
    required this.onNext,
  });

  static const _size = 48.0;

  final List<GalleryAttachment> items;
  final GalleryAttachment current;
  final bool preparing;
  final ValueChanged<GalleryAttachment> onShow;
  final VoidCallback onAdd, onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor, width: 0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: _size,
                // From the right, in the order the photos are swiped through.
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == items.length) return _AddTile(onTap: onAdd);
                    final item = items[index];
                    return _StripTile(
                      key: ValueKey(item.id),
                      item: item,
                      selected: item.id == current.id,
                      onTap: () => onShow(item),
                    );
                  },
                ),
              ),
            ),
            // Round here, as Instagram's; the other buttons keep their shape.
            Theme(
              data: theme.copyWith(
                elevatedButtonTheme: ElevatedButtonThemeData(
                  style:
                      (theme.elevatedButtonTheme.style ?? const ButtonStyle())
                          .copyWith(
                            shape: const WidgetStatePropertyAll(
                              StadiumBorder(),
                            ),
                          ),
                ),
              ),
              child: AppButton(
                label: CreatePostStrings.next,
                isExpanded: false,
                isLoading: preparing,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StripTile extends StatelessWidget {
  const _StripTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GalleryAttachment item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: PostMediaStrip._size,
          padding: EdgeInsets.all(selected ? 2 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colors.onSurface
                  : colors.onSurface.withValues(alpha: 0),
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AttachmentPicture(
              attachment: item,
              pixels: 240,
              playIconSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: CreatePostStrings.addMoreMedia,
      child: SizedBox.square(
        dimension: PostMediaStrip._size,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Material(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: AppIcon(AppIcons.add, size: 24, color: colors.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

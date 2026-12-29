import 'dart:io';

import 'package:flutter/material.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/models/photo_filter.dart';
import 'package:hywork/features/create_post/widgets/post_preview/photo_edit_scaffold.dart';

/// Shows [photo] in every look; gives back the one that was chosen.
class PhotoFilterScreen extends StatefulWidget {
  const PhotoFilterScreen({
    super.key,
    required this.photo,
    this.selected = PhotoFilter.original,
  });

  final File photo;
  final PhotoFilter selected;

  @override
  State<PhotoFilterScreen> createState() => _PhotoFilterScreenState();
}

class _PhotoFilterScreenState extends State<PhotoFilterScreen> {
  late var _filter = widget.selected;

  Widget _picture(PhotoFilter filter, int pixels, BoxFit fit) {
    final image = Image(
      image: ResizeImage(
        FileImage(widget.photo),
        width: pixels,
        height: pixels,
        policy: ResizeImagePolicy.fit,
      ),
      fit: fit,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    final matrix = filter.matrix;
    return matrix == null
        ? image
        : ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: image);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PhotoEditScaffold(
      title: CreatePostStrings.photoFilter,
      onDone: () => Navigator.of(context).pop(_filter),
      photo: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: _picture(_filter, 1440, BoxFit.contain),
      ),
      controls: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // Persian lists start from the right.
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              for (final filter in PhotoFilter.values)
                Semantics(
                  button: true,
                  selected: filter == _filter,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _filter = filter),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        children: [
                          Text(
                            filter.label,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyles.badgeLabel.copyWith(
                              color: filter == _filter
                                  ? colors.onSurface
                                  : Theme.of(context).hintColor,
                              fontWeight: filter == _filter
                                  ? AppTextStyles.bold
                                  : AppTextStyles.regular,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Container(
                            width: 84,
                            height: 84,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: filter == _filter
                                    ? colors.onSurface
                                    : colors.surface,
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _picture(filter, 240, BoxFit.cover),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

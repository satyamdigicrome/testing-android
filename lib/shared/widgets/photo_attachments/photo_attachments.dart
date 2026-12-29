import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/photo_strings.dart';
import 'package:hywork/core/media/media_compressor/media_compressor.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class PhotoAttachment {
  PhotoAttachment.remote(String this.url) : file = null;
  PhotoAttachment.local(File this.file);

  final File? file;
  String? url;
}

Future<List<PhotoAttachment>> pickPhotoAttachments({
  required int remaining,
}) async {
  if (remaining < 1) return const [];
  final picker = ImagePicker();
  final List<XFile> picked;
  if (remaining == 1) {
    final photo = await picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    picked = [?photo];
  } else {
    picked = await picker.pickMultiImage(
      limit: remaining,
      requestFullMetadata: false,
    );
  }
  return _prepared(picked.take(remaining));
}

/// Photos chosen among the files of the phone instead of its gallery.
Future<List<PhotoAttachment>> pickPhotoFileAttachments({
  required int remaining,
}) async {
  if (remaining < 1) return const [];
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
  );
  return _prepared([for (final file in picked.take(remaining)) file.xFile]);
}

Future<List<PhotoAttachment>> _prepared(Iterable<XFile> photos) async {
  final compressor = MediaCompressor();
  return [
    for (final photo in photos)
      PhotoAttachment.local(
        await compressor.compressOwnedFile(
          File(photo.path),
          kind: MediaCompressionKind.image,
        ),
      ),
  ];
}

Future<List<String>> uploadPhotoAttachments(
  List<PhotoAttachment> photos,
  Future<String> Function(File file) upload,
) async => [
  for (final photo in photos) photo.url ??= await upload(photo.file!),
];

class PhotoAttachmentStrip extends StatelessWidget {
  const PhotoAttachmentStrip({
    super.key,
    required this.photos,
    required this.onRemove,
    this.onAdd,
    this.busy = false,
  });

  static const double _size = 72;

  final List<PhotoAttachment> photos;
  final ValueChanged<PhotoAttachment>? onRemove;
  final VoidCallback? onAdd;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onRemove = this.onRemove;
    return SizedBox(
      height: _size,
      child: ListView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        children: [
          for (final photo in photos)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image(
                      image: photo.file != null
                          ? FileImage(photo.file!) as ImageProvider
                          : NetworkImage(photo.url!),
                      width: _size,
                      height: _size,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.square(
                        dimension: _size,
                        child: AppIcon(AppIcons.imageUnavailable),
                      ),
                    ),
                  ),
                  if (onRemove != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Semantics(
                        button: true,
                        label: PhotoStrings.remove,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onRemove(photo),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: CircleAvatar(
                              radius: 11,
                              backgroundColor: scheme.inverseSurface,
                              child: AppIcon(
                                AppIcons.close,
                                size: 12,
                                color: scheme.onInverseSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (onAdd != null || busy)
            Semantics(
              button: true,
              label: PhotoStrings.add,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: busy ? null : onAdd,
                child: Container(
                  width: _size,
                  height: _size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : AppIcon(
                          AppIcons.image,
                          size: 24,
                          color: scheme.outline,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

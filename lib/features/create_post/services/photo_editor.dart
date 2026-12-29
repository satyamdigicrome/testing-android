import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path/path.dart' as p;

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';

/// Changes photos of a new post. The originals are never touched: every change
/// is written to a new file.
class PhotoEditor {
  const PhotoEditor();

  /// Large enough for the size a post is uploaded in.
  static const _side = 2048;

  static File _newFile(String extension) => File(
    p.join(
      Directory.systemTemp.path,
      'hywork_photo_${DateTime.now().microsecondsSinceEpoch}_'
      '${Random().nextInt(1 << 32)}$extension',
    ),
  );

  static bool _mayBeTransparent(String path) =>
      const {'.png', '.webp'}.contains(p.extension(path).toLowerCase());

  /// The photo as it is now, upright and small enough to work on.
  Future<File> open(GalleryAttachment attachment) async {
    final edited = attachment.edited;
    if (edited != null) return edited;
    final source = attachment.picture ?? await attachment.asset?.file;
    if (source == null) throw const FileSystemException('Photo unavailable');
    final png = _mayBeTransparent(source.path);
    final target = _newFile(png ? '.png' : '.jpg');
    final result = await FlutterImageCompress.compressAndGetFile(
      source.path,
      target.path,
      minWidth: _side,
      minHeight: _side,
      quality: 94,
      format: png ? CompressFormat.png : CompressFormat.jpeg,
    );
    if (result == null) throw const FileSystemException('Photo unreadable');
    return File(result.path);
  }

  /// Opens the phone's crop page; null when the person leaves it. With [ratio]
  /// the frame keeps that shape.
  Future<File?> crop(
    BuildContext context,
    File photo, {
    required String title,
    (int, int)? ratio,
  }) async {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final light = theme.brightness == Brightness.light;
    final result = await ImageCropper().cropImage(
      sourcePath: photo.path,
      aspectRatio: ratio == null
          ? null
          : CropAspectRatio(
              ratioX: ratio.$1.toDouble(),
              ratioY: ratio.$2.toDouble(),
            ),
      compressQuality: 94,
      compressFormat: _mayBeTransparent(photo.path)
          ? ImageCompressFormat.png
          : ImageCompressFormat.jpg,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: colors.surface,
          toolbarWidgetColor: colors.onSurface,
          backgroundColor: colors.surface,
          activeControlsWidgetColor: colors.onSurface,
          statusBarLight: light,
          navBarLight: light,
          lockAspectRatio: ratio != null,
          hideBottomControls: ratio != null,
        ),
        IOSUiSettings(
          title: title,
          doneButtonTitle: AppStrings.done,
          cancelButtonTitle: AppStrings.cancel,
          aspectRatioLockEnabled: ratio != null,
          aspectRatioPickerButtonHidden: true,
          resetAspectRatioEnabled: ratio == null,
        ),
      ],
    );
    return result == null ? null : File(result.path);
  }

  Future<Size> sizeOf(File photo) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(photo.path);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = Size(
      descriptor.width.toDouble(),
      descriptor.height.toDouble(),
    );
    descriptor.dispose();
    buffer.dispose();
    return size;
  }

  /// A new copy of [photo] with the colours of [matrix] and, on top of it,
  /// whatever [draw] adds.
  Future<File> paint(
    File photo, {
    List<double>? matrix,
    void Function(Canvas canvas, Size size)? draw,
  }) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(photo.path);
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final size = Size(image.width.toDouble(), image.height.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(
      image,
      Offset.zero,
      Paint()
        ..filterQuality = FilterQuality.high
        ..colorFilter = matrix == null ? null : ColorFilter.matrix(matrix),
    );
    draw?.call(canvas, size);
    final picture = recorder.endRecording();
    final painted = await picture.toImage(image.width, image.height);
    picture.dispose();
    image.dispose();
    final bytes = await painted.toByteData(format: ui.ImageByteFormat.png);
    painted.dispose();
    if (bytes == null) throw const FileSystemException('Photo not painted');
    final png = _newFile('.png');
    await png.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    // Kept as PNG when the photo can have see-through parts.
    if (_mayBeTransparent(photo.path)) return png;
    final target = _newFile('.jpg');
    final result = await FlutterImageCompress.compressAndGetFile(
      png.path,
      target.path,
      minWidth: _side,
      minHeight: _side,
      quality: 94,
    );
    if (result == null) return png;
    await png.delete();
    return File(result.path);
  }
}

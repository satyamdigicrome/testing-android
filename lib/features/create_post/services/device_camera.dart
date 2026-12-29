import 'package:image_picker/image_picker.dart';
import 'package:video_compress_next/video_compress_next.dart';

import 'package:hywork/features/create_post/models/captured_media.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';

/// Opens the phone's own camera.
class DeviceCamera {
  const DeviceCamera();

  /// Null when the person closes the camera without taking anything.
  Future<GalleryAttachment?> takePhoto() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      requestFullMetadata: false,
    );
    return photo == null
        ? null
        : GalleryAttachment.fromFile(CameraPhotoFile(photo));
  }

  /// Null when the person closes the camera without recording anything.
  Future<GalleryAttachment?> recordVideo() async {
    final video = await ImagePicker().pickVideo(source: ImageSource.camera);
    if (video == null) return null;
    try {
      final cover = await VideoCompressor.getThumbnailFile(
        video.path,
        quality: 80,
        maxSide: 1080,
      );
      return GalleryAttachment.fromFile(CameraVideoFile(video, cover: cover));
    } catch (_) {
      return GalleryAttachment.fromFile(CameraVideoFile(video));
    }
  }
}

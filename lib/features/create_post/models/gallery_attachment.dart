import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:hywork/features/create_post/models/captured_media.dart';

class GalleryAttachment {
  const GalleryAttachment.fromAsset(AssetEntity value)
    : asset = value,
      file = null,
      preparedFile = null,
      edited = null,
      remoteUrl = null,
      _remoteId = null;

  const GalleryAttachment.fromFile(PlatformFile value)
    : asset = null,
      file = value,
      preparedFile = null,
      edited = null,
      remoteUrl = null,
      _remoteId = null;

  const GalleryAttachment.fromRemote({required String url, required String id})
    : asset = null,
      file = null,
      preparedFile = null,
      edited = null,
      remoteUrl = url,
      _remoteId = id;

  const GalleryAttachment._({
    this.asset,
    this.file,
    this.preparedFile,
    this.edited,
    this.remoteUrl,
    this._remoteId,
  });

  final AssetEntity? asset;
  final PlatformFile? file;
  final PlatformFile? preparedFile;

  /// The changed copy (cropped, filtered…) to use instead of the original.
  final File? edited;
  final String? remoteUrl;
  final String? _remoteId;

  GalleryAttachment withPreparedFile(PlatformFile value) => GalleryAttachment._(
    asset: asset,
    file: file,
    preparedFile: value,
    edited: edited,
    remoteUrl: remoteUrl,
    remoteId: _remoteId,
  );

  /// The same attachment with a changed photo, or with the original one again
  /// when [value] is null. It has to be prepared anew before it is sent.
  GalleryAttachment withEdited(File? value) => GalleryAttachment._(
    asset: asset,
    file: file,
    edited: value,
    remoteUrl: remoteUrl,
    remoteId: _remoteId,
  );

  String get id {
    if (remoteUrl != null) {
      return 'remote:${_remoteId ?? remoteUrl}';
    }
    if (asset != null) {
      return 'asset:${asset!.id}';
    }

    return 'file:${file!.path ?? file!.name}';
  }

  /// A document or other file, shown by its name rather than as a picture.
  bool get isFile => file != null && file is! CapturedFile;
  bool get isRemote => remoteUrl != null;

  bool get isVideo => asset?.type == AssetType.video || file is CameraVideoFile;

  /// A photo from the gallery or the camera, which can be edited.
  bool get isPhoto => asset?.type == AssetType.image || file is CameraPhotoFile;

  /// The picture on the phone to show for this attachment, unless it is still
  /// the original from the gallery.
  File? get picture =>
      edited ??
      switch (file) {
        CameraPhotoFile(:final xFile) => File(xFile.path),
        CameraVideoFile(:final cover) => cover,
        _ => null,
      };
}

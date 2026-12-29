import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// Something just taken with the phone's camera.
sealed class CapturedFile extends PlatformFile {
  CapturedFile(this.xFile);
  @override
  final XFile xFile;
  @override
  String get name => xFile.name;
  @override
  Uri get uri => Uri.file(xFile.path);
  @override
  int? lengthSync() => null;
  @override
  Future<int?> length() => xFile.length();
  @override
  Future<Uint8List> readAsBytes() => xFile.readAsBytes();
  @override
  Stream<Uint8List> readAsByteStream() async* {
    await for (final chunk in xFile.openRead()) {
      yield Uint8List.fromList(chunk);
    }
  }
}

final class CameraPhotoFile extends CapturedFile {
  CameraPhotoFile(super.xFile);
}

final class CameraVideoFile extends CapturedFile {
  CameraVideoFile(super.xFile, {this.cover});

  /// The picture shown for the video, when the phone could make one.
  final File? cover;
}

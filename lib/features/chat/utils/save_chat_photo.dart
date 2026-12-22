import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:photo_manager/photo_manager.dart';

/// Saves a chat photo, a web address or a file of this phone, to the gallery.
Future<void> saveChatPhoto(BuildContext context, String source) async {
  var saved = false;
  try {
    final uri = Uri.parse(source);
    final bytes = uri.scheme.startsWith('http')
        ? (await Dio().get<List<int>>(
            source,
            options: Options(
              responseType: ResponseType.bytes,
              receiveTimeout: const Duration(seconds: 30),
            ),
          )).data!
        : await File(source).readAsBytes();
    final permission = await PhotoManager.requestPermissionExtend();
    if (permission.hasAccess) {
      final name = 'hywork_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await PhotoManager.editor.saveImage(
        Uint8List.fromList(bytes),
        filename: name,
      );
      saved = true;
    }
  } catch (_) {
    // Reported below.
  }
  if (!context.mounted) return;
  if (saved) {
    AppToast.success(context, ChatStrings.photoSaved);
  } else {
    AppToast.error(context, ChatStrings.photoSaveFailed);
  }
}

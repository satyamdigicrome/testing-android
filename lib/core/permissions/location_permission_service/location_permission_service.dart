import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum LocationAccessChoice { once, whileUsing, always, deny }

class LocationPermissionService {
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> hasAccess() => Permission.locationWhenInUse.isGranted;

  Future<void> request(LocationAccessChoice choice) async {
    if (!isSupported || choice == LocationAccessChoice.deny) return;
    var status = await Permission.locationWhenInUse.status;
    if (status.isRestricted) return;
    if (status.isPermanentlyDenied) {
      await _openSettings();
      return;
    }

    if (!status.isGranted) {
      status = await Permission.locationWhenInUse.request();
    }
    if (!status.isGranted || choice != LocationAccessChoice.always) return;
    if (await Permission.locationAlways.isGranted) return;

    if (defaultTargetPlatform == TargetPlatform.android) {
      await _openSettings();
    } else {
      await Permission.locationAlways.request();
    }
  }

  Future<void> _openSettings() async {
    if (!await openAppSettings()) {
      throw StateError('Could not open location permission settings');
    }
  }
}

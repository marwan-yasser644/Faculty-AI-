import 'package:permission_handler/permission_handler.dart';

enum Access { granted, denied, blocked }

class DevicePermissions {
  Future<Access> camera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) return Access.granted;
    // "Blocked" means that the phone does not ask again; only settings help.
    return status.isPermanentlyDenied || status.isRestricted ? Access.blocked : Access.denied;
  }

  Future<void> openSettings() => openAppSettings();
}

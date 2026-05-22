import 'package:permission_handler/permission_handler.dart';

class MeshPermissionService {
  static Future<bool> requestMeshPermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
      Permission.nearbyWifiDevices,
      Permission.notification,
    ].request();

    return statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );
  }
}

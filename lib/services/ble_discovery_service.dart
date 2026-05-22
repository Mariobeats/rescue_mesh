import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BLEDiscoveryService {
  // Scan nearby BLE devices
  static Future<List<ScanResult>> scanNearbyDevices() async {
    if (await FlutterBluePlus.isScanning.first) {
      await FlutterBluePlus.stopScan();
    }

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

    await FlutterBluePlus.isScanning
        .where((isScanning) => !isScanning)
        .first;

    return await FlutterBluePlus.scanResults.first;
  }

  // Bluetooth ON/OFF check
  static Future<bool> isBluetoothAvailable() async {
    return await FlutterBluePlus.isSupported;
  }
}
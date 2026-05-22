import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:convert';
import 'dart:async';
import '../models/message_model.dart';

class MessagingService {
  static const String serviceUUID = '12345678-1234-1234-1234-123456789abc'; // Custom service UUID
  static const String messageCharacteristicUUID = 'abcd1234-1234-1234-1234-123456789abc'; // Custom characteristic

  static StreamSubscription<List<int>>? _messageSubscription;

  static Future<List<ScanResult>> scanDevices() async {
    if (await FlutterBluePlus.isScanning.first) {
      await FlutterBluePlus.stopScan();
    }

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    await FlutterBluePlus.isScanning.where((isScanning) => !isScanning).first;

    List<ScanResult> results = await FlutterBluePlus.scanResults.first;

    final seenDeviceIds = <String>{};

    final filteredResults = results.where((result) {
      final deviceName = result.device.platformName;
      final deviceId = result.device.remoteId.toString();

      if (deviceName.isEmpty) return false;
      if (!deviceName.startsWith("RMX_")) return false;
      if (deviceId.isEmpty) return false;
      if (seenDeviceIds.contains(deviceId)) return false;

      seenDeviceIds.add(deviceId);
      return true;
    }).toList();

    return filteredResults;
  }

  static Future<BluetoothDevice> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
    } catch (_) {
      // Ignore if already connected
    }
    return device;
  }

  static Future<void> sendMessage(BluetoothDevice device, Message message) async {
    List<BluetoothService> services = await device.discoverServices();
    BluetoothService messageService = services.firstWhere(
      (s) => s.uuid.toString() == serviceUUID,
      orElse: () => throw Exception('Service not found'),
    );

    BluetoothCharacteristic messageChar = messageService.characteristics.firstWhere(
      (c) => c.uuid.toString() == messageCharacteristicUUID,
      orElse: () => throw Exception('Characteristic not found'),
    );

    String jsonMessage = jsonEncode(message.toJson());
    await messageChar.write(
      utf8.encode(jsonMessage),
      withoutResponse: false,
    );
  }

  static Future<void> listenForMessages(
    BluetoothDevice device,
    Function(Message) onMessageReceived,
  ) async {
    List<BluetoothService> services = await device.discoverServices();
    BluetoothService messageService = services.firstWhere(
      (s) => s.uuid.toString() == serviceUUID,
      orElse: () => throw Exception('Service not found'),
    );

    BluetoothCharacteristic messageChar =
        messageService.characteristics.firstWhere(
      (c) => c.uuid.toString() == messageCharacteristicUUID,
      orElse: () => throw Exception('Characteristic not found'),
    );

    await messageChar.setNotifyValue(true);

    await _messageSubscription?.cancel();
    _messageSubscription = messageChar.lastValueStream.listen((value) {
      try {
        if (value.isEmpty) return;

        String jsonString = utf8.decode(value);
        Map<String, dynamic> json = jsonDecode(jsonString);
        Message message = Message.fromJson(json);
        onMessageReceived(message);
      } catch (_) {
        // Prevent crashes from malformed packets
      }
    });
  }

  static String generateDeviceName(String username) {
    return "RMX_$username";
  }

  static Future<void> disconnect(BluetoothDevice device) async {
    await _messageSubscription?.cancel();
    _messageSubscription = null;

    try {
      await device.disconnect();
    } catch (_) {
      // Ignore disconnect failures
    }
  }
}

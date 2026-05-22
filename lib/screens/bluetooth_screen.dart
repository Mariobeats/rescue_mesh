import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart' as classic_bt;
import '../services/bluetooth_service.dart' as my_bluetooth;
import 'chat_screen.dart';


class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  List<ScanResult> scanResults = [];
  List<BluetoothDevice> systemDevices = [];
  List<classic_bt.BluetoothDevice> pairedDevices = [];

  String getDeviceType(ScanResult result) {
    final name = (result.device.platformName.isNotEmpty
            ? result.device.platformName
            : result.advertisementData.advName)
        .toLowerCase();

    if (name.contains('buds') ||
        name.contains('ear') ||
        name.contains('airpods') ||
        name.contains('neckband')) {
      return 'Earphones';
    }

    if (name.contains('head') ||
        name.contains('speaker') ||
        name.contains('jbl') ||
        name.contains('boat')) {
      return 'Headphones / Audio Device';
    }

    if (name.contains('laptop') ||
        name.contains('asus') ||
        name.contains('hp') ||
        name.contains('dell') ||
        name.contains('lenovo') ||
        name.contains('macbook')) {
      return 'Laptop / Computer';
    }

    if (name.contains('iphone') ||
        name.contains('android') ||
        name.contains('redmi') ||
        name.contains('realme') ||
        name.contains('vivo') ||
        name.contains('oppo') ||
        name.contains('oneplus') ||
        name.contains('galaxy') ||
        name.contains('mobile') ||
        name.contains('phone')) {
      return 'Mobile Phone';
    }

    return 'Bluetooth Device';
  }

  IconData getDeviceIcon(ScanResult result) {
    final type = getDeviceType(result);

    if (type == 'Mobile Phone') return Icons.smartphone;
    if (type == 'Laptop / Computer') return Icons.laptop;
    //if (type == 'Earphones') return Icons.earbuds;
    //if (type == 'Headphones / Audio Device') return Icons.headphones;

    return Icons.bluetooth;
  }

  bool isPriorityDevice(ScanResult result) {
    final type = getDeviceType(result);
    return type == 'Mobile Phone' || type == 'Laptop / Computer';
  }

  Future<void> loadPairedDevices() async {
    try {
      final bonded = await classic_bt.FlutterBluetoothSerial.instance
          .getBondedDevices();

      setState(() {
        pairedDevices = bonded;
      });
    } catch (_) {
      pairedDevices = [];
    }
  }

  @override
  void initState() {
    super.initState();

    checkBluetooth();
    loadPairedDevices();

    FlutterBluePlus.adapterState.listen((state) {
      if (state != BluetoothAdapterState.on) {
        showBluetoothDialog();
      }
    });

    startScan();
  }

  void startScan() async {
    setState(() {
      scanResults.clear();
    });

    await FlutterBluePlus.stopScan();

    systemDevices = await FlutterBluePlus.systemDevices([]);

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 20),
      androidUsesFineLocation: true,
    );

    FlutterBluePlus.scanResults.listen((results) {
      if (!mounted) return;

      final combinedResults = [...scanResults, ...results];

      final validResults = combinedResults.where((r) {
        final systemMatch = systemDevices.where(
          (d) => d.remoteId == r.device.remoteId,
        );

        final deviceName = systemMatch.isNotEmpty
            ? systemMatch.first.platformName.trim()
            : r.device.platformName.trim().isNotEmpty
                ? r.device.platformName.trim()
                : r.advertisementData.advName.trim();

        return deviceName.isNotEmpty;
      }).fold<List<ScanResult>>([], (uniqueList, item) {
        final alreadyExists = uniqueList.any(
          (existing) => existing.device.remoteId == item.device.remoteId,
        );
        if (!alreadyExists) {
          uniqueList.add(item);
        }
        return uniqueList;
      });

      setState(() {
        scanResults = validResults;
      });
    });
  }

  void checkBluetooth() async {
    var state = await FlutterBluePlus.adapterState.first;

    if (state != BluetoothAdapterState.on) {
      showBluetoothDialog();
    }
  }

  void showBluetoothDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Bluetooth Required"),
          content: const Text("Please turn on Bluetooth to use this app"),
          actions: [
            TextButton(
              onPressed: () async {
                await FlutterBluePlus.turnOn();
                if (!context.mounted) return;
                Navigator.pop(context);
                checkBluetooth();
              },
              child: const Text("Turn ON"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bluetooth Devices"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: startScan,
          )
        ],
      ),
      body: scanResults.isEmpty
          ? const Center(child: Text("Scanning for Bluetooth Devices..."))
          : Builder(
              builder: (context) {
                final priorityDevices =
                    scanResults.where((r) => isPriorityDevice(r)).toList();
                final otherDevices =
                    scanResults.where((r) => !isPriorityDevice(r)).toList();

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    if (pairedDevices.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          "Paired Devices",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ...pairedDevices.map((device) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.link),
                            ),
                            title: Text(
                              device.name ?? 'Paired Device',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text('Classic Bluetooth Paired Device'),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        "Available Devices",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...priorityDevices.map((result) {
                      final device = result.device;
                      final deviceName = systemDevices
                                  .where((d) => d.remoteId == device.remoteId)
                                  .isNotEmpty
                              ? systemDevices
                                  .firstWhere((d) => d.remoteId == device.remoteId)
                                  .platformName
                              : device.platformName.isNotEmpty
                                  ? device.platformName
                                  : result.advertisementData.advName.isNotEmpty
                                      ? result.advertisementData.advName
                                      : device.remoteId.str;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(getDeviceIcon(result)),
                          ),
                          title: Text(
                            deviceName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(getDeviceType(result)),
                          trailing: SizedBox(
                            height: 38,
                            child: ElevatedButton(
                              onPressed: () async {
                                try {
                                  await my_bluetooth.MessagingService.connect(device);
                                  if (!context.mounted) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ChatScreen(device: device),
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Connection failed: $e'),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Connect',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (otherDevices.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          "Other Bluetooth Devices",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ...otherDevices.map((result) {
                        final device = result.device;
                        final deviceName = systemDevices
                                    .where((d) => d.remoteId == device.remoteId)
                                    .isNotEmpty
                                ? systemDevices
                                    .firstWhere((d) => d.remoteId == device.remoteId)
                                    .platformName
                                : device.platformName.isNotEmpty
                                    ? device.platformName
                                    : result.advertisementData.advName.isNotEmpty
                                        ? result.advertisementData.advName
                                        : device.remoteId.str;

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(getDeviceIcon(result)),
                            ),
                            title: Text(deviceName),
                            subtitle: Text(getDeviceType(result)),
                          ),
                        );
                      }),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

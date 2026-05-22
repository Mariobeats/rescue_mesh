class NearbyPeer {
  final String deviceId;
  final String username;
  final String bluetoothId;
  final int rssi;
  final String signalStrength;
  final String lastSeen;

  NearbyPeer({
    required this.deviceId,
    required this.username,
    required this.bluetoothId,
    required this.rssi,
    required this.signalStrength,
    required this.lastSeen,
  });

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'username': username,
      'bluetoothId': bluetoothId,
      'rssi': rssi,
      'signalStrength': signalStrength,
      'lastSeen': lastSeen,
    };
  }

  factory NearbyPeer.fromJson(
    Map<String, dynamic> json,
  ) {
    return NearbyPeer(
      deviceId: json['deviceId'],
      username: json['username'],
      bluetoothId: json['bluetoothId'],
      rssi: json['rssi'],
      signalStrength: json['signalStrength'],
      lastSeen: json['lastSeen'],
    );
  }
}
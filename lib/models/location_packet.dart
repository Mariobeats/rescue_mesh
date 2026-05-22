class LocationPacket {
  final double latitude;
  final double longitude;
  final double accuracy;
  final String timestamp;
  final String senderId;
  final String senderName;
  final bool isEmergency;

  LocationPacket({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    required this.senderId,
    required this.senderName,
    required this.isEmergency,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'timestamp': timestamp,
      'senderId': senderId,
      'senderName': senderName,
      'isEmergency': isEmergency,
    };
  }

  factory LocationPacket.fromJson(Map<String, dynamic> json) {
    return LocationPacket(
      latitude: json['latitude'],
      longitude: json['longitude'],
      accuracy: json['accuracy'],
      timestamp: json['timestamp'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      isEmergency: json['isEmergency'],
    );
  }
}
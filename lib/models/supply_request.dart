class SupplyRequest {
  final String requestId;
  final String senderId;
  final String senderName;
  final String type;
  final String description;
  final String timestamp;
  final bool isEmergency;

  SupplyRequest({
    required this.requestId,
    required this.senderId,
    required this.senderName,
    required this.type,
    required this.description,
    required this.timestamp,
    required this.isEmergency,
  });

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'senderId': senderId,
      'senderName': senderName,
      'type': type,
      'description': description,
      'timestamp': timestamp,
      'isEmergency': isEmergency,
    };
  }

  factory SupplyRequest.fromJson(
    Map<String, dynamic> json,
  ) {
    return SupplyRequest(
      requestId: json['requestId'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      type: json['type'],
      description: json['description'],
      timestamp: json['timestamp'],
      isEmergency: json['isEmergency'],
    );
  }
}
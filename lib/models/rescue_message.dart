class RescueMessage {
  final String messageId;
  final String type;
  final String senderId;
  final String senderName;
  final String timestamp;
  final Map<String, dynamic> payload;
  final int hopCount;
  final int maxHops;
  final String priority;
  final String status;

  RescueMessage({
    required this.messageId,
    required this.type,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
    required this.payload,
    required this.hopCount,
    required this.maxHops,
    required this.priority,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'type': type,
      'senderId': senderId,
      'senderName': senderName,
      'timestamp': timestamp,
      'payload': payload,
      'hopCount': hopCount,
      'maxHops': maxHops,
      'priority': priority,
      'status': status,
    };
  }

  factory RescueMessage.fromJson(Map<String, dynamic> json) {
    return RescueMessage(
      messageId: json['messageId'],
      type: json['type'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      timestamp: json['timestamp'],
      payload: Map<String, dynamic>.from(json['payload']),
      hopCount: json['hopCount'],
      maxHops: json['maxHops'],
      priority: json['priority'],
      status: json['status'],
    );
  }

  RescueMessage copyWith({
    int? hopCount,
    String? status,
  }) {
    return RescueMessage(
      messageId: messageId,
      type: type,
      senderId: senderId,
      senderName: senderName,
      timestamp: timestamp,
      payload: payload,
      hopCount: hopCount ?? this.hopCount,
      maxHops: maxHops,
      priority: priority,
      status: status ?? this.status,
    );
  }
}
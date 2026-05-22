class RescueProfile {
  final String username;
  final String deviceId;
  final String createdAt;
  final String? normalPin;
  final String? duressPin;

  RescueProfile({
    required this.username,
    required this.deviceId,
    required this.createdAt,
    this.normalPin,
    this.duressPin,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'deviceId': deviceId,
      'createdAt': createdAt,
      'normalPin': normalPin,
      'duressPin': duressPin,
    };
  }

  factory RescueProfile.fromJson(Map<String, dynamic> json) {
    return RescueProfile(
      username: json['username'],
      deviceId: json['deviceId'],
      createdAt: json['createdAt'],
      normalPin: json['normalPin'],
      duressPin: json['duressPin'],
    );
  }
}
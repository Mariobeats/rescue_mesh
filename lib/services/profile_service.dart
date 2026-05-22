import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/rescue_profile.dart';

class ProfileService {
  static const String profileKey = 'rescue_profile';

  // Generate unique device ID
  static String generateDeviceId() {
    final random = Random();
    return 'RMX-${100000 + random.nextInt(900000)}';
  }

  // Generate default username
  static String generateDefaultUsername() {
    final random = Random();
    return 'RMX_User${1000 + random.nextInt(9000)}';
  }

  // Create default profile
  static Future<RescueProfile> createDefaultProfile() async {
    final profile = RescueProfile(
      username: generateDefaultUsername(),
      deviceId: generateDeviceId(),
      createdAt: DateTime.now().toIso8601String(),
    );

    await saveProfile(profile);
    return profile;
  }

  // Create profile with user-entered username
  static Future<RescueProfile> createProfile(
    String username, {
    String? normalPin,
    String? duressPin,
  }) async {
    final profile = RescueProfile(
      username: username.startsWith('RMX_') ? username : 'RMX_$username',
      deviceId: generateDeviceId(),
      createdAt: DateTime.now().toIso8601String(),
      normalPin: normalPin,
      duressPin: duressPin,
    );

    await saveProfile(profile);
    return profile;
  }

  // Save profile locally
  static Future<void> saveProfile(RescueProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      profileKey,
      jsonEncode(profile.toJson()),
    );
  }

  // Load profile
  static Future<RescueProfile> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString(profileKey);

    if (profileString == null) {
      return await createDefaultProfile();
    }

    final json = jsonDecode(profileString);
    return RescueProfile.fromJson(json);
  }

  // Check if profile exists
  static Future<bool> hasProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(profileKey);
  }

  // Check if PINs are configured
  static Future<bool> hasPins() async {
    if (!await hasProfile()) return false;
    final profile = await getProfile();
    return profile.normalPin != null && profile.duressPin != null;
  }

  // Save PINs separately if needed
  static Future<void> savePins(String normalPin, String duressPin) async {
    final currentProfile = await getProfile();

    final updatedProfile = RescueProfile(
      username: currentProfile.username,
      deviceId: currentProfile.deviceId,
      createdAt: currentProfile.createdAt,
      normalPin: normalPin,
      duressPin: duressPin,
    );

    await saveProfile(updatedProfile);
  }

  // Validate PIN entered
  static Future<String> validatePin(String input) async {
    final profile = await getProfile();
    if (profile.normalPin == input) {
      return 'normal';
    }
    if (profile.duressPin == input) {
      return 'duress';
    }
    return 'invalid';
  }

  // Update username
  static Future<void> updateUsername(String newUsername) async {
    final currentProfile = await getProfile();

    final updatedProfile = RescueProfile(
      username: newUsername.startsWith('RMX_') ? newUsername : 'RMX_$newUsername',
      deviceId: currentProfile.deviceId,
      createdAt: currentProfile.createdAt,
      normalPin: currentProfile.normalPin,
      duressPin: currentProfile.duressPin,
    );

    await saveProfile(updatedProfile);
  }
}

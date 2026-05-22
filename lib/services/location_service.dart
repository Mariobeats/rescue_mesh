import 'dart:async';

import 'package:geolocator/geolocator.dart';
import '../models/location_packet.dart';
import '../models/rescue_profile.dart';

class LocationService {
  // Request location permissions
  static Future<bool> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  // Get current GPS position
  static Future<Position?> getCurrentLocation() async {
    final hasPermission = await requestLocationPermission();

    if (!hasPermission) return null;

    try {
      // Check last known position first to avoid GPS lock delays in emergencies
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        final age = DateTime.now().difference(lastKnown.timestamp);
        if (age.inMinutes < 5) {
          return lastKnown;
        }
      }

      // Request fresh location with a fast 3-second timeout instead of 8 seconds
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 3),
        ),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  // Create location packet
  static Future<LocationPacket?> createLocationPacket(
    RescueProfile profile, {
    bool isEmergency = false,
  }) async {
    final position = await getCurrentLocation();

    if (position == null) return null;

    return LocationPacket(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      timestamp: DateTime.now().toIso8601String(),
      senderId: profile.deviceId,
      senderName: profile.username,
      isEmergency: isEmergency,
    );
  }
}

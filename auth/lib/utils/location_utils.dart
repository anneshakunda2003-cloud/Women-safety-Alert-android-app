// lib/utils/location_utils.dart
import 'package:geolocator/geolocator.dart';

class LocationUtils {
  /// Returns distance in meters between two lat/lng points.
  static double distanceBetweenMeters(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  /// Get current position after checking permissions and service.
  /// Throws an Exception with a message if something is wrong.
  static Future<Position> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.best,
  }) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best, // same effect as before
        distanceFilter: 0, // optional: minimum change (in meters) before update
      ),
    );
  }
}

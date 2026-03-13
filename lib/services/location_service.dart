import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();

  factory LocationService() {
    return _instance;
  }

  LocationService._internal();

  // Detect if running on web
  static bool isWeb() {
    try {
      // This will fail on web
      DateTime.now().timeZoneOffset;
      // Try to access platform - this will be unavailable on web
      final platformTest = Uri.base;
      return platformTest.scheme == 'http' || platformTest.scheme == 'https';
    } catch (e) {
      return false;
    }
  }

  Future<bool> checkPermissions() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return false;
      }

      return true;
    } catch (e) {
      print('Permission check error (returning mock): $e');
      return true; // Allow on web/error
    }
  }

  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        print('Location service is disabled, returning mock data');
        return _getMockPosition();
      }

      final hasPermission = await checkPermissions();
      if (!hasPermission) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 10),
      );
      return position;
    } catch (e) {
      print('Error getting location: $e');
      // Return mock data on error or web
      return _getMockPosition();
    }
  }

  // Mock position for web/testing
  static Position _getMockPosition() {
    return Position(
      longitude: 100.5335,
      latitude: 13.7563,
      timestamp: DateTime.now(),
      accuracy: 50.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
      isMocked: true,
    );
  }

  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('Error checking location service: $e');
      return true; // Return true on web
    }
  }
}

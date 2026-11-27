import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Why we could not get a location (the UI reacts differently to each).
enum LocationProblem { serviceDisabled, denied, deniedForever, timeout, unknown }

class LocationException implements Exception {
  final LocationProblem problem;
  final String message;

  const LocationException(this.problem, this.message);

  @override
  String toString() => message;
}

/// Reads the device GPS with all the safety checks.
class LocationService {
  Future<Position> getCurrentPosition() async {
    // 1. Is the GPS / location service switched on at all?
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        LocationProblem.serviceDisabled,
        'Location services are turned off. Please enable GPS on your device.',
      );
    }

    // 2. Runtime permission: check first, ask only if needed.
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission(); // system dialog
      if (permission == LocationPermission.denied) {
        throw const LocationException(
          LocationProblem.denied,
          'Location permission was denied.',
        );
      }
    }
    // "Don't ask again" (Android) / "Don't Allow" (iOS):
    // the system will not show the dialog any more.
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationProblem.deniedForever,
        'Location permission is blocked. Enable it in the app settings.',
      );
    }

    // 3. Read the current position.
    try {
      return await Geolocator.getCurrentPosition(
        // Same as `desiredAccuracy: LocationAccuracy.high`;
        // newer geolocator versions pass it inside LocationSettings.
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      throw const LocationException(
        LocationProblem.timeout,
        'No GPS fix in 20 seconds. Go outside or near a window and try again.',
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        LocationProblem.serviceDisabled,
        'Location services were turned off. Please enable GPS.',
      );
    } catch (e) {
      throw LocationException(
        LocationProblem.unknown,
        'Could not get location: $e',
      );
    }
  }
}

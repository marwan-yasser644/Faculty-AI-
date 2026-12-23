import 'package:geolocator/geolocator.dart';

enum LocationProblem { off, denied, blocked, notFound }

typedef LocationResult = ({double? latitude, double? longitude, LocationProblem? problem});

/// Reads the position once, only while attendance is being recorded.
class LocationService {
  Future<LocationResult> current() async {
    LocationResult failed(LocationProblem problem) =>
        (latitude: null, longitude: null, problem: problem);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return failed(LocationProblem.blocked);
      if (permission == LocationPermission.denied) return failed(LocationProblem.denied);
      if (!await Geolocator.isLocationServiceEnabled()) return failed(LocationProblem.off);
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: Duration(seconds: 12)),
      );
      return (latitude: position.latitude, longitude: position.longitude, problem: null);
    } catch (_) {
      return failed(LocationProblem.notFound);
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

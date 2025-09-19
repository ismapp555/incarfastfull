import 'dart:async';
import 'package:location/location.dart';

class LocationService {
  final Location _location = Location();
  LocationData? _currentLocation;
  StreamSubscription<LocationData>? _locationSubscription;

  LocationData? get currentLocation => _currentLocation;

  Future<void> _checkPermissions() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        throw 'Location permission denied.';
      }
    }
  }

  Future<void> startLocationUpdates(void Function(LocationData) onLocationChanged) async {
    await _checkPermissions();

    _locationSubscription = _location.onLocationChanged.listen((LocationData newLocation) {
      _currentLocation = newLocation;
      onLocationChanged(newLocation);
    });
  }

  void stopLocationUpdates() {
    _locationSubscription?.cancel();
  }

  Future<LocationData> getCurrentLocation() async {
    await _checkPermissions();
    return await _location.getLocation();
  }
}

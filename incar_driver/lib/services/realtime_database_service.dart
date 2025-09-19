import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:location/location.dart';

class RealtimeDatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  StreamSubscription<LocationData>? _locationSubscription;

  void updateDriverLocation(String driverId, LocationData location) {
    _database.ref('drivers/$driverId/location').set({
      'latitude': location.latitude,
      'longitude': location.longitude,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void stopLocationUpdates() {
    _locationSubscription?.cancel();
  }
}

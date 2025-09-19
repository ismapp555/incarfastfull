import 'package:firebase_database/firebase_database.dart';

class RealtimeDatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  Stream<DatabaseEvent> getDriverLocationStream(String driverId) {
    return _database.ref('drivers/$driverId/location').onValue;
  }
}

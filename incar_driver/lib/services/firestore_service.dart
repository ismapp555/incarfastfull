import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:incar_driver/models/ride_request.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> toggleAvailability(bool isAvailable) async {
    String? driverId = _auth.currentUser?.uid;
    if (driverId == null) return;

    await _firestore.collection('drivers').doc(driverId).set({
      'isAvailable': isAvailable,
    }, SetOptions(merge: true));
  }

  Stream<List<RideRequest>> rideRequestsStream(String vehicleType) {
    return _firestore
        .collection('rideRequests')
        .where('status', isEqualTo: 'pending')
        .where('vehicleType', isEqualTo: vehicleType)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RideRequest.fromFirestore(doc)).toList();
    });
  }

 Stream<RideRequest?> activeRideStream(String rideId) {
    return _firestore
        .collection('rideRequests')
        .doc(rideId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return RideRequest.fromFirestore(snapshot);
      } else {
        return null;
      }
    });
  }

  Future<void> acceptRideRequest(String rideId, String driverId) async {
    await _firestore.collection('rideRequests').doc(rideId).update({
      'status': 'accepted',
      'driverId': driverId,
    });
  }

  Future<void> startRide(String rideId) async {
    await _firestore.collection('rideRequests').doc(rideId).update({
      'status': 'in_progress',
    });
  }

  Future<void> completeRide(String rideId) async {
    await _firestore.collection('rideRequests').doc(rideId).update({
      'status': 'completed',
    });
  }

  Future<void> cancelRide(String rideId) async {
    await _firestore.collection('rideRequests').doc(rideId).update({
      'status': 'cancelled',
    });
  }


  Future<void> declineRideRequest(String rideId) async {
    await _firestore.collection('rideRequests').doc(rideId).update({
      'status': 'declined',
    });
  }
}

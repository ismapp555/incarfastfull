
import 'package:cloud_firestore/cloud_firestore.dart';

class RideRequest {
  final String id;
  final String pickupAddress;
  final String? destinationAddress;
  final double price;
  final String status;
  final String? driverId;

  RideRequest({
    required this.id,
    required this.pickupAddress,
    this.destinationAddress,
    required this.price,
    required this.status,
    this.driverId,
  });

  factory RideRequest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RideRequest(
      id: doc.id,
      pickupAddress: data['pickupAddress'] ?? '',
      destinationAddress: data['destinationAddress'],
      // The price might be an int or double from Firestore
      price: (data['estimatedPrice'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] ?? 'unknown',
      driverId: data['driverId'],
    );
  }

  //copyWith method to update the object
  RideRequest copyWith({
    String? id,
    String? pickupAddress,
    String? destinationAddress,
    double? price,
    String? status,
    String? driverId,
  }) {
    return RideRequest(
      id: id ?? this.id,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      price: price ?? this.price,
      status: status ?? this.status,
      driverId: driverId ?? this.driverId,
    );
  }
}

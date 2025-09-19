import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:incar_driver/models/ride_request.dart';
import 'package:incar_driver/services/firestore_service.dart';
import 'package:incar_driver/services/location_service.dart';
import 'package:incar_driver/services/realtime_database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Services
  final LocationService _locationService = LocationService();
  final RealtimeDatabaseService _realtimeDbService = RealtimeDatabaseService();
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Map State
  GoogleMapController? _mapController;

  // Ride State
  bool _isAvailable = false;
  RideRequest? _currentRide;
  StreamSubscription<List<RideRequest>>? _rideRequestSubscription;
  StreamSubscription<RideRequest?>? _activeRideSubscription;

  // Location Update State
  Timer? _locationUpdateTimer;

  @override
  void initState() {
    super.initState();
    _initializeLocationAndListeners();
  }

  void _initializeLocationAndListeners() async {
    await _locationService.startLocationUpdates((location) {
      if (_mapController != null) {
        _mapController!.animateCamera(CameraUpdate.newLatLng(
          LatLng(location.latitude!, location.longitude!),
        ));
      }
    });
    _listenForRideRequests();
  }

  // Listens for general ride requests when available
  void _listenForRideRequests() {
    if (_auth.currentUser == null) return;
    _rideRequestSubscription?.cancel();
    // TODO: Get vehicle type from driver's profile
    _rideRequestSubscription = _firestoreService.rideRequestsStream('suv').listen((rideRequests) {
      if (rideRequests.isNotEmpty && _currentRide == null && _isAvailable) {
        _showRideRequestDialog(rideRequests.first);
      }
    });
  }

  // Listens to the currently active ride for status changes
  void _listenToActiveRide(String rideId) {
    _activeRideSubscription?.cancel();
    _activeRideSubscription = _firestoreService.activeRideStream(rideId).listen((ride) {
      if (mounted) {
        setState(() {
          _currentRide = ride;
        });
         if (ride == null || ride.status == 'completed' || ride.status == 'cancelled') {
          _resetToAvailable();
        }
      }
    });
  }


  void _showRideRequestDialog(RideRequest rideRequest) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('New Ride Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pickup: ${rideRequest.pickupAddress}'),
            Text('Price: \$${rideRequest.price.toStringAsFixed(2)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
               // No need to do anything, the stream will eventually remove the request
              Navigator.of(context).pop();
            },
            child: const Text('Decline'),
          ),
          TextButton(
            onPressed: () {
              _acceptRide(rideRequest);
              Navigator.of(context).pop();
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  void _acceptRide(RideRequest ride) {
    final driverId = _auth.currentUser!.uid;
    _firestoreService.acceptRideRequest(ride.id, driverId).then((_) {
       if (mounted) {
        setState(() {
          _currentRide = ride.copyWith(status: 'accepted', driverId: driverId);
          _isAvailable = false; // Driver is no longer available
        });
        _rideRequestSubscription?.cancel(); // Stop listening for new rides
        _listenToActiveRide(ride.id);
        _startSendingLocationUpdates();
      }
    });
  }


  void _startCurrentRide() {
    if (_currentRide != null) {
      _firestoreService.startRide(_currentRide!.id);
    }
  }

  void _completeCurrentRide() {
    if (_currentRide != null) {
      _firestoreService.completeRide(_currentRide!.id);
    }
  }

    void _cancelCurrentRide() {
    if (_currentRide != null) {
      _firestoreService.cancelRide(_currentRide!.id);
    }
  }


  // Resets the driver state to be available for new rides
  void _resetToAvailable() {
    _stopLocationUpdates();
    _activeRideSubscription?.cancel();
     if (mounted) {
      setState(() {
        _currentRide = null;
        _isAvailable = true; // Make driver available again
      });
    }
    _listenForRideRequests(); // Start listening for new rides again
  }


  void _startSendingLocationUpdates() {
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final user = _auth.currentUser;
      if (user != null && _currentRide != null) {
        final location = await _locationService.getCurrentLocation();
        if (location != null) {
          _realtimeDbService.updateDriverLocation(user.uid, location);
        }
      }
    });
  }

  void _stopLocationUpdates() {
    _locationUpdateTimer?.cancel();
  }

  Future<void> _logout() async {
    await _auth.signOut();
    _stopLocationUpdates();
    _rideRequestSubscription?.cancel();
    _activeRideSubscription?.cancel();
  }

  void _toggleAvailability(bool value) {
    setState(() {
      _isAvailable = value;
    });
    _firestoreService.toggleAvailability(value);
     if (value) {
      _listenForRideRequests();
    } else {
      _rideRequestSubscription?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('inCar Driver'),
        actions: [
          if (_currentRide == null) // Only show toggle if not in a ride
            Switch(
              value: _isAvailable,
              onChanged: _toggleAvailability,
            ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.7749, -122.4194),
              zoom: 12,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
          ),
          if (_currentRide != null) _buildRideControlPanel(),
        ],
      ),
    );
  }

  Widget _buildDrawer() => Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
             DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.tealAccent,
              ),
              child: Text(
                'inCar Driver',
                style: TextStyle(color: Colors.black, fontSize: 24),
              ),
            ),
            ListTile(leading: const Icon(Icons.history), title: const Text('Ride History'), onTap: () {}),
            ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () {}),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: _logout),
          ],
        ),
      );

  Widget _buildRideControlPanel() {
    if (_currentRide == null) return const SizedBox.shrink();

    final status = _currentRide!.status;
    final pickup = _currentRide!.pickupAddress;
    final destination = _currentRide!.destinationAddress ?? 'Not specified';

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Card(
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pickup: $pickup', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Destination: $destination'),
              const SizedBox(height: 20),
              if (status == 'accepted')
                ElevatedButton(
                  onPressed: _startCurrentRide,
                  child: const Text('START RIDE'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                ),
              if (status == 'in_progress')
                ElevatedButton(
                  onPressed: _completeCurrentRide,
                  child: const Text('COMPLETE RIDE'),
                   style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                ),
              const SizedBox(height: 10),
               if (status == 'accepted' || status == 'in_progress')
                  TextButton(
                    onPressed: _cancelCurrentRide,
                    child: const Text('Cancel Ride', style: TextStyle(color: Colors.red)),
                  )
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _locationService.stopLocationUpdates();
    _stopLocationUpdates();
    _rideRequestSubscription?.cancel();
    _activeRideSubscription?.cancel();
    super.dispose();
  }
}

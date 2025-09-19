import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:incar_passenger/app/home/domain/vehicle_type.dart';
import 'package:incar_passenger/app/home/services/realtime_database_service.dart';
import 'package:incar_passenger/theme/map_style.dart';
import 'package:permission_handler/permission_handler.dart';

import 'widgets/address_bubble.dart';
import 'widgets/confirm_address_button.dart';
import 'widgets/vehicle_selection_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Map State
  GoogleMapController? _mapController;
  bool _locationPermissionGranted = false;
  final LatLng _initialCameraPosition = const LatLng(48.8566, 2.3522);
  final Set<Marker> _markers = {};

  // Address & Geocoding State
  String _currentAddress = 'Déplacez la carte pour choisir...';
  bool _isGeocoding = false;
  LatLng? _selectedLocation;

  // UI State
  bool _isAddressBubbleVisible = false;
  bool _isVehiclePanelVisible = false;
  final double _panelHeight = 340.0;

  // Vehicle Selection
  int? _selectedVehicleIndex;
  final _vehicleSelectionKey = GlobalKey<VehicleSelectionWidgetState>();
  final List<VehicleType> _vehicleTypes = const [
    VehicleType(name: 'Berline', imagePath: 'assets/images/sedan.png', estimatedPrice: 12.50, capacity: 4, color: Colors.blue),
    VehicleType(name: 'Car Luxe', imagePath: 'assets/images/luxury.png', estimatedPrice: 18.75, capacity: 4, color: Color(0xFF424242)),
    VehicleType(name: 'SUV', imagePath: 'assets/images/suv.png', estimatedPrice: 25.00, capacity: 6, color: Colors.grey),
    VehicleType(name: 'Van', imagePath: 'assets/images/van.png', estimatedPrice: 30.00, capacity: 8, color: Colors.red),
  ];

  // Ride State
  bool _isRideInProgress = false;
  String? _rideId;
  String? _rideStatus;
  StreamSubscription<DocumentSnapshot>? _rideSubscription;
  final RealtimeDatabaseService _rtdbService = RealtimeDatabaseService();
  StreamSubscription<DatabaseEvent>? _driverLocationSubscription;

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _rideSubscription?.cancel();
    _driverLocationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    setState(() => _locationPermissionGranted = status.isGranted);
    if (status.isPermanentlyDenied) openAppSettings();
  }

  // === MAP & GEOLOCATION ===

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController!.setMapStyle(mapStyle);
  }

  void _onCameraMoveStarted() {
    if (_isAddressBubbleVisible) {
      setState(() {
        _isAddressBubbleVisible = false;
        _isVehiclePanelVisible = false;
        _selectedVehicleIndex = null;
        _vehicleSelectionKey.currentState?.resetSelection();
      });
    }
  }

  void _onCameraIdle() async {
    if (_mapController == null || _isRideInProgress) return;
    setState(() => _isGeocoding = true);

    final bounds = await _mapController!.getVisibleRegion();
    final center = LatLng(
      (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
      (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
    );

    _selectedLocation = center;
    await _updateAddressFromLatLng(center);

    setState(() {
      _isGeocoding = false;
      _isAddressBubbleVisible = true;
    });
  }

  Future<void> _updateAddressFromLatLng(LatLng latLng) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() => _currentAddress = "${p.street}, ${p.locality}");
      } else {
        setState(() => _currentAddress = "Adresse non trouvée");
      }
    } catch (e) {
      log("Reverse geocoding error: $e");
      setState(() => _currentAddress = "Impossible de récupérer l'adresse");
    }
  }

  // === UI ACTIONS ===

  void _onAddressConfirmed() {
    setState(() => _isVehiclePanelVisible = true);
  }

  void _onVehicleSelected(int index) {
    setState(() => _selectedVehicleIndex = index);
  }

  void _confirmRide() async {
    if (_selectedLocation == null || _selectedVehicleIndex == null) return;
    final vehicle = _vehicleTypes[_selectedVehicleIndex!];
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Handle user not logged in
      return;
    }

    setState(() {
      _isRideInProgress = true;
      _isVehiclePanelVisible = false;
      _isAddressBubbleVisible = false;
      _rideStatus = 'pending';
    });

    final rideRequest = {
      'passengerId': user.uid,
      'pickupAddress': _currentAddress,
      'pickupLocation': GeoPoint(_selectedLocation!.latitude, _selectedLocation!.longitude),
      'vehicleType': vehicle.name,
      'estimatedPrice': vehicle.estimatedPrice,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      final docRef = await FirebaseFirestore.instance.collection('rideRequests').add(rideRequest);
      _rideId = docRef.id;
      _listenToRideRequest(_rideId!);
    } catch (e) {
      log("Error creating ride request: $e");
      _resetRideState();
    }
  }

  void _cancelRide() async {
    if (_rideId != null) {
      await FirebaseFirestore.instance
          .collection('rideRequests')
          .doc(_rideId!)
          .update({'status': 'cancelled'});
    }
    _resetRideState();
  }

  // === RIDE STATE MANAGEMENT ===

  void _listenToRideRequest(String rideId) {
    _rideSubscription = FirebaseFirestore.instance
        .collection('rideRequests')
        .doc(rideId)
        .snapshots()
        .listen((snapshot) {
      if (!snapshot.exists) {
        _resetRideState();
        return;
      }

      final data = snapshot.data()!;
      final status = data['status'] as String?;

      setState(() => _rideStatus = status);

      switch (status) {
        case 'accepted':
          final driverId = data['driverId'] as String?;
          if (driverId != null) _startListeningToDriverLocation(driverId);
          break;
        case 'completed':
        case 'cancelled':
          _resetRideState();
          break;
      }
    });
  }

  void _startListeningToDriverLocation(String driverId) {
    _driverLocationSubscription?.cancel();
    _driverLocationSubscription = _rtdbService.getDriverLocationStream(driverId).listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        final lat = data['latitude'] as double?;
        final lng = data['longitude'] as double?;
        if (lat != null && lng != null) {
          final driverLatLng = LatLng(lat, lng);
          _updateDriverMarker(driverLatLng);
        }
      }
    });
  }

  void _updateDriverMarker(LatLng position) {
    final driverMarker = Marker(
      markerId: const MarkerId('driver'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      infoWindow: const InfoWindow(title: 'Chauffeur'),
    );
    setState(() => _markers.add(driverMarker));
    // Optionally animate camera
    // _mapController?.animateCamera(CameraUpdate.newLatLng(position));
  }

  void _resetRideState() {
    _driverLocationSubscription?.cancel();
    _rideSubscription?.cancel();
    setState(() {
      _isRideInProgress = false;
      _rideId = null;
      _rideStatus = null;
      _selectedVehicleIndex = null;
      _markers.clear();
    });
  }

  String _getStatusMessage(String? status) {
    switch (status) {
      case 'pending':
        return 'Recherche d\'un chauffeur...';
      case 'accepted':
        return 'Votre chauffeur est en route !';
      case 'in_progress':
        return 'Course en cours...';
      case 'completed':
        return 'Course terminée. Merci !';
      case 'cancelled':
        return 'Course annulée.';
      default:
        return '...';
    }
  }

  Future<void> _logout() async {
    _resetRideState();
    await FirebaseAuth.instance.signOut();
  }

  // === WIDGET BUILDERS ===

  @override
  Widget build(BuildContext context) {
    final safeArea = MediaQuery.of(context).padding;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      body: Stack(
        children: [
          _buildGoogleMap(),
          if (!_isRideInProgress) _buildCenterPin(),
          if (!_isRideInProgress) _buildAddressBubble(safeArea),
          if (!_isRideInProgress) _buildSlidingPanel(safeArea),
          if (_isRideInProgress) _buildRideStatusIndicator(safeArea),
        ],
      ),
    );
  }

  Widget _buildGoogleMap() {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: _isRideInProgress ? 120 : (_isVehiclePanelVisible ? _panelHeight : 0)),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: _initialCameraPosition, zoom: 15.0),
        onMapCreated: _onMapCreated,
        onCameraMoveStarted: _onCameraMoveStarted,
        onCameraIdle: _onCameraIdle,
        myLocationEnabled: _locationPermissionGranted,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        markers: _markers,
      ),
    );
  }

  Widget _buildCenterPin() {
    return Center(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: _isVehiclePanelVisible ? _panelHeight : 0),
        child: const IgnorePointer(child: Icon(Icons.location_pin, color: Color(0xFFB4F8C8), size: 50)),
      ),
    );
  }

  Widget _buildAddressBubble(EdgeInsets safeArea) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      top: _isAddressBubbleVisible ? safeArea.top + kToolbarHeight - 10 : -100,
      left: 16,
      right: 16,
      child: AddressBubble(
        address: _currentAddress,
        isLoading: _isGeocoding,
        onTap: _onAddressConfirmed,
      ),
    );
  }

  Widget _buildSlidingPanel(EdgeInsets safeArea) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      bottom: _isVehiclePanelVisible ? 0 : -_panelHeight,
      left: 0,
      right: 0,
      child: Container(
        height: _panelHeight,
        padding: EdgeInsets.fromLTRB(24, 24, 24, safeArea.bottom + 10),
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 20, spreadRadius: -10)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Choisir un véhicule', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            VehicleSelectionWidget(
              key: _vehicleSelectionKey,
              vehicleTypes: _vehicleTypes,
              onVehicleSelected: _onVehicleSelected,
            ),
            const SizedBox(height: 24),
            ConfirmAddressButton(onPressed: _confirmRide, isEnabled: _selectedVehicleIndex != null),
          ],
        ),
      ),
    );
  }

  Widget _buildRideStatusIndicator(EdgeInsets safeArea) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Card(
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _getStatusMessage(_rideStatus),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (_rideStatus == 'pending' || _rideStatus == 'accepted' || _rideStatus == 'in_progress') ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _cancelRide,
                  child: const Text('Annuler la course', style: TextStyle(color: Colors.red)),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}

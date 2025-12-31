import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/rounded_bottom_sheet.dart';
import '../widgets/modern_button.dart';

class AddressSelectionScreen extends StatefulWidget {
  final String? pickupAddress;
  final double? pickupLat;
  final double? pickupLng;
  final String? dropoffAddress;
  final double? dropoffLat;
  final double? dropoffLng;

  const AddressSelectionScreen({
    super.key,
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
  });

  @override
  State<AddressSelectionScreen> createState() => _AddressSelectionScreenState();
}

class _AddressSelectionScreenState extends State<AddressSelectionScreen> {
  GoogleMapController? _mapController;
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();
  
  LatLng? _pickupLocation;
  LatLng? _dropoffLocation;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _pickupController.text = widget.pickupAddress ?? '';
    _dropoffController.text = widget.dropoffAddress ?? '';
    
    if (widget.pickupLat != null && widget.pickupLng != null) {
      _pickupLocation = LatLng(widget.pickupLat!, widget.pickupLng!);
    }
    if (widget.dropoffLat != null && widget.dropoffLng != null) {
      _dropoffLocation = LatLng(widget.dropoffLat!, widget.dropoffLng!);
    }
    
    _updateMap();
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _updateMap() {
    setState(() {
      _markers.clear();
      _polylines.clear();

      // Add pickup marker
      if (_pickupLocation != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('pickup'),
            position: _pickupLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
            infoWindow: const InfoWindow(title: 'Pickup Location'),
          ),
        );
      }

      // Add dropoff marker
      if (_dropoffLocation != null) {
        _markers.add(
          Marker(
            markerId: const MarkerId('dropoff'),
            position: _dropoffLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: const InfoWindow(title: 'Dropoff Location'),
          ),
        );
      }

      // Add polyline if both locations are set
      if (_pickupLocation != null && _dropoffLocation != null) {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: [_pickupLocation!, _dropoffLocation!],
            color: AppTheme.primaryOrange,
            width: 4,
          ),
        );
      }
    });

    // Fit bounds if both locations exist
    if (_pickupLocation != null && _dropoffLocation != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              _pickupLocation!.latitude < _dropoffLocation!.latitude
                  ? _pickupLocation!.latitude
                  : _dropoffLocation!.latitude,
              _pickupLocation!.longitude < _dropoffLocation!.longitude
                  ? _pickupLocation!.longitude
                  : _dropoffLocation!.longitude,
            ),
            northeast: LatLng(
              _pickupLocation!.latitude > _dropoffLocation!.latitude
                  ? _pickupLocation!.latitude
                  : _dropoffLocation!.latitude,
              _pickupLocation!.longitude > _dropoffLocation!.longitude
                  ? _pickupLocation!.longitude
                  : _dropoffLocation!.longitude,
            ),
          ),
          100,
        ),
      );
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _updateMap();
  }

  Future<void> _selectLocation(bool isPickup) async {
    // In real app, open location picker
    // For now, simulate location selection
    final location = LatLng(37.7749, -122.4194);
    
    setState(() {
      if (isPickup) {
        _pickupLocation = location;
        _pickupController.text = '123 Main St, City';
      } else {
        _dropoffLocation = location;
        _dropoffController.text = '456 Oak Ave, City';
      }
    });
    
    _updateMap();
  }

  void _confirmAddresses() {
    if (_pickupLocation != null && _dropoffLocation != null) {
      Navigator.pop(context, {
        'pickup': {
          'address': _pickupController.text,
          'lat': _pickupLocation!.latitude,
          'lng': _pickupLocation!.longitude,
        },
        'dropoff': {
          'address': _dropoffController.text,
          'lat': _dropoffLocation!.latitude,
          'lng': _dropoffLocation!.longitude,
        },
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Addresses'),
      ),
      body: Stack(
        children: [
          // Map Background
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _pickupLocation ?? _dropoffLocation ?? const LatLng(37.7749, -122.4194),
              zoom: 13,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onTap: (LatLng location) {
              // Handle map tap to set location
            },
          ),
          // Rounded Bottom Sheet with Form
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: RoundedBottomSheet(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Pickup & Dropoff Locations',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _pickupController,
                      decoration: InputDecoration(
                        labelText: 'Pickup Address',
                        prefixIcon: const Icon(Icons.location_on, color: AppTheme.primaryOrange),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.map),
                          onPressed: () => _selectLocation(true),
                        ),
                      ),
                      readOnly: true,
                      onTap: () => _selectLocation(true),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _dropoffController,
                      decoration: InputDecoration(
                        labelText: 'Dropoff Address',
                        prefixIcon: const Icon(Icons.location_on, color: AppTheme.error),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.map),
                          onPressed: () => _selectLocation(false),
                        ),
                      ),
                      readOnly: true,
                      onTap: () => _selectLocation(false),
                    ),
                    const SizedBox(height: 24),
                    ModernButton(
                      label: 'Confirm Addresses',
                      onPressed: (_pickupLocation != null && _dropoffLocation != null)
                          ? _confirmAddresses
                          : null,
                      icon: Icons.check,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


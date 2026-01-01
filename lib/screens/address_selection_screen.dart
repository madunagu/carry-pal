import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_button.dart';
import '../theme/icons.dart';
import '../services/places_service.dart';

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

  bool _showPickupSearch = false;
  bool _showDropoffSearch = false;
  List<PlacePrediction> _pickupPredictions = [];
  List<PlacePrediction> _dropoffPredictions = [];
  bool _isLoadingPickup = false;
  bool _isLoadingDropoff = false;
  String? _sessionToken;
  bool _hasApiError = false;
  String _apiErrorMessage = '';

  @override
  void initState() {
    super.initState();
    _sessionToken = PlacesService.generateSessionToken();
    _pickupController.text = widget.pickupAddress ?? '';
    _dropoffController.text = widget.dropoffAddress ?? '';

    // Check if Google Places API is available
    _checkApiAvailability();

    if (widget.pickupLat != null && widget.pickupLng != null) {
      _pickupLocation = LatLng(widget.pickupLat!, widget.pickupLng!);
    }
    if (widget.dropoffLat != null && widget.dropoffLng != null) {
      _dropoffLocation = LatLng(widget.dropoffLat!, widget.dropoffLng!);
    }

    _updateMap();
  }

  Future<void> _checkApiAvailability() async {
    try {
      // Try a simple API call to check if the key is configured
      await PlacesService.searchPlaces('test', sessionToken: _sessionToken);
    } catch (e) {
      if (e.toString().contains('API key not configured')) {
        setState(() {
          _hasApiError = true;
          _apiErrorMessage =
              'Google Places API not configured. Manual address entry only.';
        });
      }
    }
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
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen),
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
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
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
            color: AppTheme.primary,
            width: 4,
          ),
        );
      }
    });

    // Fit bounds if both locations exist
    if (_pickupLocation != null &&
        _dropoffLocation != null &&
        _mapController != null) {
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

  Future<void> _onPlaceSelected(
      PlacePrediction prediction, bool isPickup) async {
    try {
      setState(() {
        if (isPickup) {
          _isLoadingPickup = true;
        } else {
          _isLoadingDropoff = true;
        }
      });

      // Get detailed place information
      final placeDetails = await PlacesService.getPlaceDetails(
        prediction.placeId,
        sessionToken: _sessionToken,
      );

      final location = LatLng(placeDetails.latitude, placeDetails.longitude);

      setState(() {
        if (isPickup) {
          _pickupLocation = location;
          _pickupController.text = placeDetails.formattedAddress;
          _showPickupSearch = false;
          _pickupPredictions = [];
          _isLoadingPickup = false;
        } else {
          _dropoffLocation = location;
          _dropoffController.text = placeDetails.formattedAddress;
          _showDropoffSearch = false;
          _dropoffPredictions = [];
          _isLoadingDropoff = false;
        }
      });

      _updateMap();

      // Animate camera to selected location
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(location, 16),
        );
      }
    } catch (e) {
      setState(() {
        if (isPickup) {
          _isLoadingPickup = false;
        } else {
          _isLoadingDropoff = false;
        }
      });

      // Show error to user
      final errorMessage = e.toString().contains('Exception:')
          ? e
              .toString()
              .substring(e.toString().indexOf('Exception:') + 10)
              .trim()
          : e.toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get location details: $errorMessage'),
          backgroundColor: AppTheme.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _searchPlaces(String query, bool isPickup) async {
    if (query.isEmpty) {
      setState(() {
        if (isPickup) {
          _pickupPredictions = [];
        } else {
          _dropoffPredictions = [];
        }
      });
      return;
    }

    try {
      setState(() {
        if (isPickup) {
          _isLoadingPickup = true;
        } else {
          _isLoadingDropoff = true;
        }
      });

      final predictions = await PlacesService.searchPlaces(
        query,
        sessionToken: _sessionToken,
      );

      setState(() {
        if (isPickup) {
          _pickupPredictions = predictions;
          _isLoadingPickup = false;
        } else {
          _dropoffPredictions = predictions;
          _isLoadingDropoff = false;
        }
      });
    } catch (e) {
      setState(() {
        if (isPickup) {
          _isLoadingPickup = false;
        } else {
          _isLoadingDropoff = false;
        }
      });

      // Show error to user
      final errorMessage = e.toString().contains('Exception:')
          ? e
              .toString()
              .substring(e.toString().indexOf('Exception:') + 10)
              .trim()
          : e.toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to search locations: $errorMessage'),
          backgroundColor: AppTheme.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _togglePickupSearch() {
    setState(() {
      _showPickupSearch = !_showPickupSearch;
      _showDropoffSearch = false;
      if (!_showPickupSearch) {
        _pickupPredictions = [];
      }
    });
  }

  void _toggleDropoffSearch() {
    setState(() {
      _showDropoffSearch = !_showDropoffSearch;
      _showPickupSearch = false;
      if (!_showDropoffSearch) {
        _dropoffPredictions = [];
      }
    });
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
              target: _pickupLocation ??
                  _dropoffLocation ??
                  const LatLng(37.7749, -122.4194),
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
          // Draggable Scrollable Sheet with Form
          DraggableScrollableSheet(
            initialChildSize: 0.4, // Start at 40% of screen height
            minChildSize: 0.3, // Minimum 30% of screen height
            maxChildSize: 0.9, // Maximum 90% of screen height
            builder: (BuildContext context, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag Handle
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.textMuted.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Pickup & Dropoff Locations',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (_hasApiError) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.warningLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppTheme.warning.withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(AppIcons.warning,
                                        color: AppTheme.warning, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _apiErrorMessage,
                                        style: TextStyle(
                                          color: AppTheme.warningDark,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            // Pickup Address Field with Places Search
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: _pickupController,
                                  decoration: InputDecoration(
                                    labelText: 'Pickup Address',
                                    prefixIcon: const Icon(AppIcons.location,
                                        color: AppTheme.primary),
                                    suffixIcon: _hasApiError
                                        ? null
                                        : IconButton(
                                            icon: Icon(_showPickupSearch
                                                ? Icons.close
                                                : AppIcons.search),
                                            onPressed: _togglePickupSearch,
                                          ),
                                  ),
                                  readOnly: _hasApiError ? false : true,
                                  onTap:
                                      _hasApiError ? null : _togglePickupSearch,
                                ),
                                if (_showPickupSearch) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      color: AppTheme.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border:
                                          Border.all(color: AppTheme.border),
                                    ),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: TextField(
                                            decoration: InputDecoration(
                                              hintText: _hasApiError
                                                  ? 'Enter pickup address manually'
                                                  : 'Search for pickup location',
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                            onChanged: _hasApiError
                                                ? null
                                                : (query) =>
                                                    _searchPlaces(query, true),
                                            enabled: !_hasApiError,
                                          ),
                                        ),
                                        if (_isLoadingPickup)
                                          const Expanded(
                                            child: Center(
                                                child:
                                                    CircularProgressIndicator()),
                                          )
                                        else
                                          Expanded(
                                            child: ListView.builder(
                                              itemCount:
                                                  _pickupPredictions.length,
                                              itemBuilder: (context, index) {
                                                final prediction =
                                                    _pickupPredictions[index];
                                                return ListTile(
                                                  leading: const Icon(
                                                      AppIcons.location,
                                                      color: AppTheme.primary),
                                                  title:
                                                      Text(prediction.mainText),
                                                  subtitle: Text(
                                                      prediction.secondaryText),
                                                  onTap: () => _onPlaceSelected(
                                                      prediction, true),
                                                );
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Dropoff Address Field with Places Search
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: _dropoffController,
                                  decoration: InputDecoration(
                                    labelText: 'Dropoff Address',
                                    prefixIcon: const Icon(AppIcons.location,
                                        color: AppTheme.error),
                                    suffixIcon: _hasApiError
                                        ? null
                                        : IconButton(
                                            icon: Icon(_showDropoffSearch
                                                ? Icons.close
                                                : AppIcons.search),
                                            onPressed: _toggleDropoffSearch,
                                          ),
                                  ),
                                  readOnly: _hasApiError ? false : true,
                                  onTap: _hasApiError
                                      ? null
                                      : _toggleDropoffSearch,
                                ),
                                if (_showDropoffSearch) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      color: AppTheme.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border:
                                          Border.all(color: AppTheme.border),
                                    ),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: TextField(
                                            decoration: InputDecoration(
                                              hintText: _hasApiError
                                                  ? 'Enter dropoff address manually'
                                                  : 'Search for dropoff location',
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                            onChanged: _hasApiError
                                                ? null
                                                : (query) =>
                                                    _searchPlaces(query, false),
                                            enabled: !_hasApiError,
                                          ),
                                        ),
                                        if (_isLoadingDropoff)
                                          const Expanded(
                                            child: Center(
                                                child:
                                                    CircularProgressIndicator()),
                                          )
                                        else
                                          Expanded(
                                            child: ListView.builder(
                                              itemCount:
                                                  _dropoffPredictions.length,
                                              itemBuilder: (context, index) {
                                                final prediction =
                                                    _dropoffPredictions[index];
                                                return ListTile(
                                                  leading: const Icon(
                                                      AppIcons.location,
                                                      color: AppTheme.error),
                                                  title:
                                                      Text(prediction.mainText),
                                                  subtitle: Text(
                                                      prediction.secondaryText),
                                                  onTap: () => _onPlaceSelected(
                                                      prediction, false),
                                                );
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 24),
                            ModernButton(
                              label: 'Confirm Addresses',
                              onPressed: (_pickupLocation != null &&
                                      _dropoffLocation != null)
                                  ? _confirmAddresses
                                  : null,
                              icon: Icons.check,
                              width: double.infinity,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

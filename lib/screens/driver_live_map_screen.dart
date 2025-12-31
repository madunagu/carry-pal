import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../models/route.dart' as route_model;
import '../widgets/modern_button.dart';

class DriverLiveMapScreen extends StatefulWidget {
  final route_model.Route route;

  const DriverLiveMapScreen({super.key, required this.route});

  @override
  State<DriverLiveMapScreen> createState() => _DriverLiveMapScreenState();
}

class _DriverLiveMapScreenState extends State<DriverLiveMapScreen> {
  GoogleMapController? _mapController;
  LatLng _currentLocation = const LatLng(37.7749, -122.4194);
  int _currentStopIndex = 0;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    if (widget.route.stops.isNotEmpty) {
      _currentLocation = LatLng(
        widget.route.stops[0].latitude,
        widget.route.stops[0].longitude,
      );
      _updatePolylines();
      _updateMarkers();
    }
  }

  void _updatePolylines() {
    final points = widget.route.stops.map((stop) {
      return LatLng(stop.latitude, stop.longitude);
    }).toList();

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: points,
          color: AppTheme.primaryOrange,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };
    });
  }

  void _updateMarkers() {
    setState(() {
      _markers = widget.route.stops.asMap().entries.map((entry) {
        final index = entry.key;
        final stop = entry.value;
        final isCurrent = index == _currentStopIndex;
        final isCompleted = index < _currentStopIndex;

        return Marker(
          markerId: MarkerId('stop_$index'),
          position: LatLng(stop.latitude, stop.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isCurrent
                ? BitmapDescriptor.hueGreen
                : isCompleted
                    ? BitmapDescriptor.hueBlue
                    : BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(
            title: 'Stop ${stop.stopNumber}',
            snippet: stop.address,
          ),
        );
      }).toSet();

      // Add current location marker
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLocation, 15),
    );
  }

  void _nextStop() {
    if (_currentStopIndex < widget.route.stops.length - 1) {
      setState(() {
        _currentStopIndex++;
        final nextStop = widget.route.stops[_currentStopIndex];
        _currentLocation = LatLng(nextStop.latitude, nextStop.longitude);
        _updateMarkers();
      });
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation, 15),
      );
    }
  }

  void _completeStop() {
    // Mark current stop as completed
    _nextStop();
  }

  @override
  Widget build(BuildContext context) {
    final currentStop = _currentStopIndex < widget.route.stops.length
        ? widget.route.stops[_currentStopIndex]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Route ${widget.route.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh route
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            polylines: _polylines,
            markers: _markers,
            onTap: (LatLng position) {
              // Handle map tap
            },
          ),
          // Current Stop Info Card
          if (currentStop != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Stop ${currentStop.stopNumber}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryOrange,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_currentStopIndex + 1}/${widget.route.stops.length}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentStop.address,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${currentStop.parcels.length} parcel(s)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (currentStop.estimatedArrival != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'ETA: ${_formatTime(currentStop.estimatedArrival!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      ModernButton(
                        label: 'Complete Stop',
                        onPressed: _completeStop,
                        icon: Icons.check_circle,
                        width: double.infinity,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Route Summary Bottom Sheet
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildRouteStat(
                      Icons.local_shipping,
                      '${widget.route.totalParcels}',
                      'Parcels',
                    ),
                    _buildRouteStat(
                      Icons.route,
                      '${widget.route.totalDistance.toStringAsFixed(1)} km',
                      'Distance',
                    ),
                    _buildRouteStat(
                      Icons.access_time,
                      '${widget.route.stops.length - _currentStopIndex}',
                      'Stops Left',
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

  Widget _buildRouteStat(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.primaryOrange, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}



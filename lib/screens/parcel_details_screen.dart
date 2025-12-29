import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import '../widgets/status_badge.dart';
import '../widgets/rounded_bottom_sheet.dart';
import 'messages_screen.dart';

class ParcelDetailsScreen extends StatefulWidget {
  final Parcel parcel;

  const ParcelDetailsScreen({super.key, required this.parcel});

  @override
  State<ParcelDetailsScreen> createState() => _ParcelDetailsScreenState();
}

class _ParcelDetailsScreenState extends State<ParcelDetailsScreen> {
  GoogleMapController? _mapController;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    if (widget.parcel.latitude != null && widget.parcel.longitude != null) {
      final location = LatLng(
        widget.parcel.latitude!,
        widget.parcel.longitude!,
      );

      setState(() {
        _markers.add(
          Marker(
            markerId: const MarkerId('delivery_location'),
            position: location,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(
              title: widget.parcel.recipientAddress,
            ),
          ),
        );

        // Add route polyline if we have both pickup and dropoff
        // For now, just show the delivery location
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (widget.parcel.latitude != null && widget.parcel.longitude != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(widget.parcel.latitude!, widget.parcel.longitude!),
          15,
        ),
      );
    }
  }

  Color _getStatusColor(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.pending:
        return AppTheme.statusPending;
      case ParcelStatus.batched:
        return AppTheme.statusBatched;
      case ParcelStatus.inTransit:
        return AppTheme.statusInTransit;
      case ParcelStatus.delivered:
        return AppTheme.statusDelivered;
      case ParcelStatus.delayed:
        return AppTheme.statusDelayed;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Parcel ${widget.parcel.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MessagesScreen(
                    driverName: 'Mike Driver',
                    parcelId: widget.parcel.id,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Background
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: widget.parcel.latitude != null && widget.parcel.longitude != null
                  ? LatLng(widget.parcel.latitude!, widget.parcel.longitude!)
                  : const LatLng(37.7749, -122.4194),
              zoom: 15,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
          // Rounded Bottom Sheet with Details
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: RoundedBottomSheet(
              height: MediaQuery.of(context).size.height * 0.6,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Badges
                    Row(
                      children: [
                        StatusBadge(
                          label: widget.parcel.status.displayName,
                          color: _getStatusColor(widget.parcel.status),
                          icon: Icons.local_shipping,
                        ),
                        if (widget.parcel.isUrgent) ...[
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: 'Urgent',
                            color: AppTheme.error,
                            icon: Icons.priority_high,
                          ),
                        ],
                        if (widget.parcel.batchId != null) ...[
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: 'Batched',
                            color: AppTheme.primaryBlue,
                            icon: Icons.inventory_2,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Parcel Information
                    Text(
                      'Parcel Information',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Parcel ID', widget.parcel.id),
                    _buildInfoRow('Size', widget.parcel.size.name.toUpperCase()),
                    if (widget.parcel.cost != null)
                      _buildInfoRow(
                        'Cost',
                        '\$${widget.parcel.cost!.toStringAsFixed(2)}',
                      ),
                    if (widget.parcel.batchSavings != null)
                      _buildInfoRow(
                        'Batch Savings',
                        '-\$${widget.parcel.batchSavings!.toStringAsFixed(2)}',
                      ),
                    const Divider(height: 32),
                    Text(
                      'Sender',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Name', widget.parcel.senderName),
                    const Divider(height: 32),
                    Text(
                      'Recipient',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Name', widget.parcel.recipientName),
                    _buildInfoRow('Address', widget.parcel.recipientAddress),
                    _buildInfoRow('Phone', widget.parcel.recipientPhone),
                    if (widget.parcel.deliveryTimeWindow != null) ...[
                      const Divider(height: 32),
                      _buildInfoRow(
                        'Delivery Window',
                        _formatDateTime(widget.parcel.deliveryTimeWindow!),
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Tracking Timeline
                    Text(
                      'Tracking Timeline',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildTimeline(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(BuildContext context) {
    final statuses = [
      if (widget.parcel.status.index >= ParcelStatus.pending.index)
        _TimelineItem('Parcel Created', DateTime.now().subtract(const Duration(hours: 2)), true),
      if (widget.parcel.status.index >= ParcelStatus.batched.index)
        _TimelineItem('Batched', DateTime.now().subtract(const Duration(hours: 1)), true),
      if (widget.parcel.status.index >= ParcelStatus.pickedUp.index)
        _TimelineItem('Picked Up', DateTime.now().subtract(const Duration(minutes: 30)), true),
      if (widget.parcel.status.index >= ParcelStatus.inTransit.index)
        _TimelineItem('In Transit', DateTime.now().subtract(const Duration(minutes: 15)), true),
      if (widget.parcel.status == ParcelStatus.delivered)
        _TimelineItem('Delivered', DateTime.now(), true),
    ];

    return Column(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isLast = index == statuses.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isCompleted
                        ? AppTheme.primaryGreen
                        : AppTheme.border,
                  ),
                  child: item.isCompleted
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: item.isCompleted
                        ? AppTheme.primaryGreen
                        : AppTheme.border,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _formatDateTime(item.time),
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

class _TimelineItem {
  final String label;
  final DateTime time;
  final bool isCompleted;

  _TimelineItem(this.label, this.time, this.isCompleted);
}

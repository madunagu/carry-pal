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
  bool _isSheetExpanded = false; // Start collapsed
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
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
        backgroundColor: AppTheme.background,
        body: Stack(
          children: [
            // Map Background
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: widget.parcel.latitude != null &&
                        widget.parcel.longitude != null
                    ? LatLng(widget.parcel.latitude!, widget.parcel.longitude!)
                    : const LatLng(37.7749, -122.4194),
                zoom: 15,
              ),
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
            ),

            // Custom Toolbar
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  // Back Button
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Title
                  Expanded(
                    child: Text(
                      'Parcel ${widget.parcel.id}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Message Button
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.message_outlined,
                        color: AppTheme.primaryBlue,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              driverName: widget.parcel.driverName ?? 'Mike Driver',
                              driverImageUrl: widget.parcel.driverImageUrl,
                              parcelId: widget.parcel.id,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Draggable Bottom Sheet
            RoundedBottomSheet(
              draggable: true,
              minHeight: MediaQuery.of(context).size.height * 0.4,
              maxHeight: MediaQuery.of(context).size.height * 0.95,
              initialHeightFraction: 0.4, // Start at 40% height (showing map, clearly collapsed)
              backgroundColor: AppTheme.surface,
              scrollController: _scrollController,
              onExpansionChanged: (isExpanded) {
                setState(() {
                  _isSheetExpanded = isExpanded;
                });
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                // reverse: true,
                // physics: const NeverScrollableScrollPhysics(),
                physics: _isSheetExpanded
                    ? const AlwaysScrollableScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20), // Increased padding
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
                          const SizedBox(width: 10),
                          const StatusBadge(
                            label: 'Urgent',
                            color: AppTheme.error,
                            icon: Icons.priority_high,
                          ),
                        ],
                        if (widget.parcel.batchId != null) ...[
                          const SizedBox(width: 10),
                          const StatusBadge(
                            label: 'Batched',
                            color: AppTheme.primaryBlue,
                            icon: Icons.inventory_2,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 28),
                    // Parcel Information
                    Text(
                      'Parcel Information',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 24, // Larger
                          ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('Parcel ID', widget.parcel.id),
                    _buildInfoRow(
                        'Size', widget.parcel.size.name.toUpperCase()),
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
                    const Divider(height: 36),
                    Text(
                      'Sender',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 24,
                          ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('Name', widget.parcel.senderName),
                    const Divider(height: 36),
                    Text(
                      'Recipient',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 24,
                          ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('Name', widget.parcel.recipientName),
                    _buildInfoRow('Address', widget.parcel.recipientAddress),
                    _buildInfoRow('Phone', widget.parcel.recipientPhone),
                    if (widget.parcel.deliveryTimeWindow != null) ...[
                      const Divider(height: 36),
                      _buildInfoRow(
                        'Delivery Window',
                        _formatDateTime(widget.parcel.deliveryTimeWindow!),
                      ),
                    ],
                    const SizedBox(height: 28),
                    // Tracking Timeline
                    Text(
                      'Tracking Timeline',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 24,
                          ),
                    ),
                    const SizedBox(height: 20),
                    _buildTimeline(context),
                  ],
                ),
              ),
            ),
          ],
        ));
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140, // Increased width
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16, // Larger
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16, // Larger
                fontWeight: FontWeight.w600,
                height: 1.4,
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
        _TimelineItem('Parcel Created',
            DateTime.now().subtract(const Duration(hours: 2)), true),
      if (widget.parcel.status.index >= ParcelStatus.batched.index)
        _TimelineItem(
            'Batched', DateTime.now().subtract(const Duration(hours: 1)), true),
      if (widget.parcel.status.index >= ParcelStatus.pickedUp.index)
        _TimelineItem('Picked Up',
            DateTime.now().subtract(const Duration(minutes: 30)), true),
      if (widget.parcel.status.index >= ParcelStatus.inTransit.index)
        _TimelineItem('In Transit',
            DateTime.now().subtract(const Duration(minutes: 15)), true),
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
                  width: 28, // Larger
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isCompleted
                        ? AppTheme.primaryOrange
                        : AppTheme.border,
                  ),
                  child: item.isCompleted
                      ? const Icon(
                          Icons.check,
                          size: 18, // Larger
                          color: Colors.white,
                        )
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 3, // Thicker
                    height: 50, // Longer
                    color: item.isCompleted
                        ? AppTheme.primaryOrange
                        : AppTheme.border,
                  ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16, // Larger
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateTime(item.time),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14, // Larger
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

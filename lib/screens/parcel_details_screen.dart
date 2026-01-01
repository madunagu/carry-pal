import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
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
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(
              title: widget.parcel.recipientAddress,
            ),
          ),
        );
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
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.5,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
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
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                    ),
                    // Gradient overlay for better text readability when collapsed
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withOpacity(0.1),
                          ],
                          stops: const [0.0, 0.3, 0.7, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              leading: Container(
                margin: const EdgeInsets.all(8),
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
              actions: [
                Container(
                  margin: const EdgeInsets.all(8),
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
                      color: AppTheme.primary,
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
              title: Text(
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
          ];
        },
        body: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Badges
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.parcel.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getStatusColor(widget.parcel.status).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        widget.parcel.status.displayName,
                        style: TextStyle(
                          color: _getStatusColor(widget.parcel.status),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.parcel.isUrgent) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.error.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Urgent',
                          style: TextStyle(
                            color: AppTheme.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (widget.parcel.batchId != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.primary.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Batched',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 28),
                // Parcel Information
                Text(
                  'Parcel Information',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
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
                if (widget.parcel.description != null &&
                    widget.parcel.description!.isNotEmpty)
                  _buildInfoRow('Description', widget.parcel.description!),
                const Divider(height: 36),
                Text(
                  'Timeline',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                      ),
                ),
                const SizedBox(height: 20),
                _buildTimeline(context),
                const SizedBox(height: 40), // Extra padding at bottom
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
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
        _TimelineItem('Parcel Created',
            DateTime.now().subtract(const Duration(hours: 2)), true),
      if (widget.parcel.status.index >= ParcelStatus.batched.index)
        _TimelineItem('Added to Batch',
            DateTime.now().subtract(const Duration(hours: 1)), true),
      if (widget.parcel.status.index >= ParcelStatus.pickedUp.index)
        _TimelineItem('Picked Up',
            DateTime.now().subtract(const Duration(minutes: 45)), true),
      if (widget.parcel.status.index >= ParcelStatus.inTransit.index)
        _TimelineItem('In Transit',
            DateTime.now().subtract(const Duration(minutes: 30)), true),
      if (widget.parcel.status.index >= ParcelStatus.delivered.index)
        _TimelineItem('Delivered',
            DateTime.now().subtract(const Duration(minutes: 5)), true),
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
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: item.isCompleted ? AppTheme.primary : AppTheme.border,
                    shape: BoxShape.circle,
                  ),
                  child: item.isCompleted
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 12,
                        )
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: item.isCompleted ? AppTheme.primary : AppTheme.border,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      color: item.isCompleted ? AppTheme.textPrimary : AppTheme.textSecondary,
                      fontSize: 16,
                      fontWeight: item.isCompleted ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(item.timestamp),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (!isLast) const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

class _TimelineItem {
  final String title;
  final DateTime timestamp;
  final bool isCompleted;

  _TimelineItem(this.title, this.timestamp, this.isCompleted);
}
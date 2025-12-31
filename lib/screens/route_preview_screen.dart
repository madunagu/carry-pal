import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/route.dart' as route_model;
import 'parcel_details_screen.dart';

class RoutePreviewScreen extends StatelessWidget {
  final route_model.Route route;

  const RoutePreviewScreen({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Route ${route.id}'),
      ),
      body: Column(
        children: [
          // Route Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryOrange.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: AppTheme.border),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildRouteStat(
                      Icons.local_shipping,
                      '${route.totalParcels}',
                      'Parcels',
                    ),
                    _buildRouteStat(
                      Icons.route,
                      '${route.totalDistance.toStringAsFixed(1)} km',
                      'Distance',
                    ),
                    _buildRouteStat(
                      Icons.access_time,
                      '${route.stops.length}',
                      'Stops',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Driver: ${route.driverName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      'ETA: ${_formatTime(route.estimatedEndTime)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Map Placeholder
          Container(
            height: 300,
            color: AppTheme.background,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Map View',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Optimized route with ${route.stops.length} stops',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Route Stops List
          Expanded(
            child: ListView.builder(
              itemCount: route.stops.length,
              itemBuilder: (context, index) {
                final stop = route.stops[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryOrange.withOpacity(0.1),
                      child: Text(
                        '${stop.stopNumber}',
                        style: const TextStyle(
                          color: AppTheme.primaryOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(stop.address),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${stop.parcels.length} parcel(s)'),
                        if (stop.estimatedArrival != null)
                          Text(
                            'ETA: ${_formatTime(stop.estimatedArrival!)}',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    children: stop.parcels.map((parcel) {
                      return ListTile(
                        leading: const Icon(Icons.inventory_2, size: 20),
                        title: Text('Parcel ${parcel.id}'),
                        subtitle: Text(parcel.recipientName),
                        trailing: parcel.isUrgent
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Urgent',
                                  style: TextStyle(
                                    color: AppTheme.error,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ParcelDetailsScreen(parcel: parcel),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryOrange, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryOrange,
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


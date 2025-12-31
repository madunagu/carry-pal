import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import '../data/mock_data.dart';
import '../widgets/profile_image.dart';
import 'parcel_details_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get delivered and past parcels
    final historyParcels = [
      ...MockData.mockParcels,
      // Add more delivered parcels for history
      Parcel(
        id: 'P005',
        trackingId: 'CP123456793',
        senderName: 'John Doe',
        recipientName: 'Alice Johnson',
        recipientAddress: '789 Market St, City',
        recipientPhone: '+1234567895',
        size: ParcelSize.medium,
        status: ParcelStatus.delivered,
        isUrgent: false,
        deliveryType: DeliveryType.standard,
        latitude: 37.7849,
        longitude: -122.4094,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        cost: 20.00,
        driverId: 'D001',
        driverName: 'Mike Driver',
        driverPhone: '+1234567899',
      ),
      Parcel(
        id: 'P006',
        trackingId: 'CP123456794',
        senderName: 'John Doe',
        recipientName: 'Bob Smith',
        recipientAddress: '321 Oak Ave, City',
        recipientPhone: '+1234567896',
        size: ParcelSize.large,
        status: ParcelStatus.delivered,
        isUrgent: false,
        deliveryType: DeliveryType.express,
        latitude: 37.7649,
        longitude: -122.4294,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        cost: 30.00,
        driverId: 'D002',
        driverName: 'Sarah Driver',
        driverPhone: '+1234567898',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery History'),
      ),
      body: historyParcels.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: AppTheme.textSecondary),
                  const SizedBox(height: 16),
                  Text(
                    'No delivery history',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your past deliveries will appear here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: historyParcels.length,
              itemBuilder: (context, index) {
                final parcel = historyParcels[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ParcelDetailsScreen(parcel: parcel),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Parcel ${parcel.id}',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.qr_code,
                                          size: 14,
                                          color: AppTheme.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          parcel.trackingId,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                fontFamily: 'monospace',
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: parcel.status == ParcelStatus.delivered
                                      ? AppTheme.statusDelivered.withOpacity(0.1)
                                      : AppTheme.statusPending.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  parcel.status.displayName,
                                  style: TextStyle(
                                    color: parcel.status == ParcelStatus.delivered
                                        ? AppTheme.statusDelivered
                                        : AppTheme.statusPending,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            parcel.recipientAddress,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          // Driver Details
                          if (parcel.driverName != null) ...[
                            const Divider(height: 24),
                            Row(
                              children: [
                                ProfileImage(
                                  imageUrl: parcel.driverImageUrl,
                                  initials: parcel.driverName!.substring(0, 2).toUpperCase(),
                                  size: 40,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Delivery Driver',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                      ),
                                      Text(
                                        parcel.driverName!,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                if (parcel.driverPhone != null)
                                  IconButton(
                                    icon: const Icon(Icons.phone),
                                    color: AppTheme.primaryOrange,
                                    onPressed: () async {
                                      final uri = Uri.parse('tel:${parcel.driverPhone}');
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(uri);
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Could not make phone call'),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}


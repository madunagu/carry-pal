import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import '../widgets/status_badge.dart';

class ParcelDetailsScreen extends StatelessWidget {
  final Parcel parcel;

  const ParcelDetailsScreen({super.key, required this.parcel});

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
        title: Text('Parcel ${parcel.id}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _getStatusColor(parcel.status).withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.border,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  StatusBadge(
                    label: parcel.status.displayName,
                    color: _getStatusColor(parcel.status),
                    icon: Icons.local_shipping,
                  ),
                  if (parcel.isUrgent) ...[
                    const SizedBox(height: 12),
                    StatusBadge(
                      label: 'Urgent',
                      color: AppTheme.error,
                      icon: Icons.priority_high,
                    ),
                  ],
                  if (parcel.batchId != null) ...[
                    const SizedBox(height: 12),
                    StatusBadge(
                      label: 'Batched (Save \$${(parcel.batchSavings ?? 0).toStringAsFixed(2)})',
                      color: AppTheme.primaryBlue,
                      icon: Icons.inventory_2,
                    ),
                  ],
                ],
              ),
            ),
            // Parcel Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Parcel Information',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Parcel ID', parcel.id),
                  _buildInfoRow('Size', parcel.size.name.toUpperCase()),
                  if (parcel.cost != null)
                    _buildInfoRow(
                      'Cost',
                      '\$${parcel.cost!.toStringAsFixed(2)}',
                    ),
                  if (parcel.batchSavings != null)
                    _buildInfoRow(
                      'Batch Savings',
                      '\$${parcel.batchSavings!.toStringAsFixed(2)}',
                    ),
                  const Divider(height: 32),
                  Text(
                    'Sender',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Name', parcel.senderName),
                  const Divider(height: 32),
                  Text(
                    'Recipient',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Name', parcel.recipientName),
                  _buildInfoRow('Address', parcel.recipientAddress),
                  _buildInfoRow('Phone', parcel.recipientPhone),
                  if (parcel.deliveryTimeWindow != null) ...[
                    const Divider(height: 32),
                    _buildInfoRow(
                      'Delivery Window',
                      _formatDateTime(parcel.deliveryTimeWindow!),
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
          ],
        ),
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
      if (parcel.status.index >= ParcelStatus.pending.index)
        _TimelineItem('Parcel Created', DateTime.now().subtract(const Duration(hours: 2)), true),
      if (parcel.status.index >= ParcelStatus.batched.index)
        _TimelineItem('Batched', DateTime.now().subtract(const Duration(hours: 1)), true),
      if (parcel.status.index >= ParcelStatus.pickedUp.index)
        _TimelineItem('Picked Up', DateTime.now().subtract(const Duration(minutes: 30)), true),
      if (parcel.status.index >= ParcelStatus.inTransit.index)
        _TimelineItem('In Transit', DateTime.now().subtract(const Duration(minutes: 15)), true),
      if (parcel.status == ParcelStatus.delivered)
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
                padding:  EdgeInsets.only(bottom: isLast ? 0 : 16),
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


import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/parcel.dart';
import '../models/batch.dart';
import '../widgets/modern_button.dart';

class PickupTimelineScreen extends StatelessWidget {
  final List<Parcel> parcels;
  final Batch? batch;

  const PickupTimelineScreen({
    super.key,
    required this.parcels,
    this.batch,
  });

  @override
  Widget build(BuildContext context) {
    final isBatched = batch != null;
    final urgentParcels = parcels.where((p) => p.isUrgent).toList();
    final batchedParcels = parcels.where((p) => p.batchId != null).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isBatched ? 'Batch Pickup Timeline' : 'Pickup Timeline'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Batch Info Card
            if (isBatched && batch != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2,
                            color: AppTheme.primaryBlue,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Batch ${batch!.id}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  '${batch!.parcels.length} parcels • Save \$${batch!.totalSavings.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            // Urgent Pickups Section
            if (urgentParcels.isNotEmpty) ...[
              Text(
                'Urgent Pickups',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...urgentParcels.map((parcel) => _buildTimelineItem(
                    context,
                    parcel,
                    isUrgent: true,
                  )),
              const SizedBox(height: 24),
            ],
            // Batched Pickups Section
            if (batchedParcels.isNotEmpty) ...[
              Text(
                'Batched Pickups',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...batchedParcels.map((parcel) => _buildTimelineItem(
                    context,
                    parcel,
                    isBatched: true,
                  )),
            ],
            // Timeline
            const SizedBox(height: 24),
            Text(
              'Pickup Schedule',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildTimeline(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    Parcel parcel, {
    bool isUrgent = false,
    bool isBatched = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isUrgent
              ? AppTheme.error.withOpacity(0.1)
              : AppTheme.primaryBlue.withOpacity(0.1),
          child: Icon(
            isUrgent ? Icons.priority_high : Icons.inventory_2,
            color: isUrgent ? AppTheme.error : AppTheme.primaryBlue,
          ),
        ),
        title: Text('Parcel ${parcel.id}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(parcel.recipientAddress),
            const SizedBox(height: 4),
            Row(
              children: [
                if (isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Urgent',
                      style: TextStyle(
                        color: AppTheme.error,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (isBatched) ...[
                  if (isUrgent) const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Batched',
                      style: TextStyle(
                        color: AppTheme.primaryBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: ModernButton(
          label: 'Start',
          onPressed: () {
            // Start pickup
          },
          type: ButtonType.outline,
        ),
      ),
    );
  }

  Widget _buildTimeline(BuildContext context) {
    final timelineSteps = [
      _TimelineStep('Batch Confirmed', DateTime.now().subtract(const Duration(hours: 2)), true),
      _TimelineStep('Driver Assigned', DateTime.now().subtract(const Duration(hours: 1)), true),
      _TimelineStep('En Route to Pickup', DateTime.now().subtract(const Duration(minutes: 30)), true),
      _TimelineStep('Pickup Started', DateTime.now().subtract(const Duration(minutes: 15)), true),
      _TimelineStep('Pickup Complete', null, false),
    ];

    return Column(
      children: timelineSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isLast = index == timelineSteps.length - 1;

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
                    color: step.isCompleted
                        ? AppTheme.primaryOrange
                        : AppTheme.border,
                  ),
                  child: step.isCompleted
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
                    height: 60,
                    color: step.isCompleted
                        ? AppTheme.primaryOrange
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
                      step.label,
                      style: TextStyle(
                        fontWeight: step.isCompleted
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 14,
                        color: step.isCompleted
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    if (step.time != null)
                      Text(
                        _formatDateTime(step.time!),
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

class _TimelineStep {
  final String label;
  final DateTime? time;
  final bool isCompleted;

  _TimelineStep(this.label, this.time, this.isCompleted);
}



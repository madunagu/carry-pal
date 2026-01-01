import 'package:flutter/material.dart';
import '../models/parcel.dart';
import '../theme/app_theme.dart';

/// Horizontal status slider showing parcel delivery progress
class StatusSlider extends StatelessWidget {
  final ParcelStatus status;

  const StatusSlider({
    super.key,
    required this.status,
  });

  double _getProgress() {
    switch (status) {
      case ParcelStatus.pending:
        return 0.0;
      case ParcelStatus.batched:
        return 0.2;
      case ParcelStatus.pickedUp:
        return 0.4;
      case ParcelStatus.inTransit:
        return 0.7;
      case ParcelStatus.delivered:
        return 1.0;
      case ParcelStatus.delayed:
        return 0.5;
    }
  }

  Color _getProgressColor() {
    switch (status) {
      case ParcelStatus.pending:
        return AppTheme.statusPending;
      case ParcelStatus.batched:
        return AppTheme.statusBatched;
      case ParcelStatus.pickedUp:
        return AppTheme.primaryBlue;
      case ParcelStatus.inTransit:
        return AppTheme.statusInTransit;
      case ParcelStatus.delivered:
        return AppTheme.statusDelivered;
      case ParcelStatus.delayed:
        return AppTheme.statusDelayed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _getProgress();
    final color = _getProgressColor();
    final size = MediaQuery.of(context).size;
    return SizedBox(
      height: 40,
      width: size.width - 80,
      child: Stack(
        children: [
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     _buildStatusDot(ParcelStatus.pending, progress >= 0.0),
          //     _buildStatusDot(ParcelStatus.batched, progress >= 0.2),
          //     _buildStatusDot(ParcelStatus.pickedUp, progress >= 0.4),
          //     _buildStatusDot(ParcelStatus.inTransit, progress >= 0.7),
          //     _buildStatusDot(ParcelStatus.delivered, progress >= 1.0),
          //   ],
          // ),
          Positioned(
            top: 20,
            left: 0,
            width: size.width - 80,
            height: 5,
            child: Container(
              height: 5,
              width: size.width - 80,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: progress * (size.width - 80) -4,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: const Color(0X44FFFFFF),
                // boxShadow: [
                //   BoxShadow(
                //     color: _getStatusColor(status).withOpacity(0.3),
                //     blurRadius: 6,
                //     offset: const Offset(0, 2),
                //   ),
                // ],
              ),
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getStatusIcon(status),
                  color: Colors.black,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(ParcelStatus dotStatus, bool isCompleted) {
    final isCurrent = status == dotStatus;
    final color =
        isCompleted || isCurrent ? _getStatusColor(dotStatus) : AppTheme.border;

    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: isCurrent ? Border.all(color: color, width: 3) : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _getStatusLabel(dotStatus),
          style: TextStyle(
            fontSize: 8,
            color: isCompleted || isCurrent
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Color _getStatusColor(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.pending:
        return AppTheme.statusPending;
      case ParcelStatus.batched:
        return AppTheme.statusBatched;
      case ParcelStatus.pickedUp:
        return AppTheme.primaryBlue;
      case ParcelStatus.inTransit:
        return AppTheme.statusInTransit;
      case ParcelStatus.delivered:
        return AppTheme.statusDelivered;
      case ParcelStatus.delayed:
        return AppTheme.statusDelayed;
    }
  }

  String _getStatusLabel(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.pending:
        return 'Pending';
      case ParcelStatus.batched:
        return 'Batched';
      case ParcelStatus.pickedUp:
        return 'Picked';
      case ParcelStatus.inTransit:
        return 'Transit';
      case ParcelStatus.delivered:
        return 'Delivered';
      case ParcelStatus.delayed:
        return 'Delayed';
    }
  }

  IconData _getStatusIcon(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.pending:
        return Icons.schedule;
      case ParcelStatus.batched:
        return Icons.inventory_2;
      case ParcelStatus.inTransit:
        return Icons.local_shipping;
      case ParcelStatus.delivered:
        return Icons.check_circle;
      case ParcelStatus.delayed:
        return Icons.error;
      default:
        return Icons.help;
    }
  }
}


import 'package:flutter/material.dart';
import '../models/parcel.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import 'status_slider.dart';

class ParcelCard extends StatelessWidget {
  final Parcel parcel;
  final VoidCallback? onTap;

  const ParcelCard({
    super.key,
    required this.parcel,
    this.onTap,
  });

  Color _getStatusColor(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.pending:
        return AppTheme.warning;
      case ParcelStatus.batched:
        return AppTheme.info;
      case ParcelStatus.inTransit:
        return AppTheme.primary;
      case ParcelStatus.delivered:
        return AppTheme.success;
      case ParcelStatus.delayed:
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width - 40,
      decoration: BoxDecoration(
        gradient: parcel.isUrgent
            ? AppTheme.accentGradient
            : AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.textPrimary.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // SVG Background
            // Positioned.fill(
            //   child: SvgPicture.asset(
            //     'images/parcel_backgrounds/parcel_bg.svg',
            //     fit: BoxFit.cover,
            //   ),
            // ),
            SizedBox(
              width: MediaQuery.of(context).size.width - 40,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 8),
                          decoration: BoxDecoration(
                              color: _getStatusColor(parcel.status),
                              borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            '${parcel.status.displayName}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        if (parcel.isUrgent) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(
                                  AppIcons.timer,
                                  size: 16,
                                  color: AppTheme.error,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'Urgent',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '#${parcel.trackingId}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      parcel.recipientName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 16,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${parcel.description}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          AppIcons.location,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            parcel.recipientAddress,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 14,
                                    ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    if (parcel.batchId != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              AppIcons.package,
                              size: 16,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Batched (Save \$${parcel.batchSavings?.toStringAsFixed(2) ?? '0.00'})',
                              style: const TextStyle(
                                color: AppTheme.primaryBlue,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Status Slider with circular indicator at end
                    const SizedBox(height: 20),
                    StatusSlider(status: parcel.status),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

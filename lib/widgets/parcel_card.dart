import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/parcel.dart';
import '../theme/app_theme.dart';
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
    return Container(
      width: MediaQuery.of(context).size.width - 40,
      decoration: BoxDecoration(
        color:
            parcel.isUrgent ? const Color(0XFFCFC7FA) : const Color(0xFFEEEFF4),
        borderRadius: BorderRadius.circular(40),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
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
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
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
                                  Icons.lock_clock,
                                  size: 16,
                                  color: Colors.redAccent,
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
                          Icons.location_on,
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
                              Icons.inventory_2,
                              size: 16,
                              color: AppTheme.primaryBlue,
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

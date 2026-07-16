import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/booking_model.dart';
import 'status_badge.dart';
import 'shoot_details_card.dart';
import 'provider_avatar.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback? onViewDetails;

  const BookingCard({super.key, required this.booking, this.onViewDetails});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                if (booking.studio != null) ...[
                  ProviderAvatar(radius: 18, imageUrl: booking.studio!.imageUrl, name: booking.studio!.name),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(booking.studio!.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ] else
                  const Expanded(
                    child: Text('Order Requested',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                StatusBadge(status: booking.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ShootDetailsCard(
              date: booking.shootDate,
              time: booking.shootTime,
              address: booking.shootAddress,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Booked on: ${booking.bookedOn}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                GestureDetector(
                  onTap: onViewDetails,
                  child: const Text('View Details',
                      style: TextStyle(fontSize: 13, color: AppColors.linkBlue, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

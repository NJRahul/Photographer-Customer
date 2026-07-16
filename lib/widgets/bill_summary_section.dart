import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/booking_model.dart';

class BillSummarySection extends StatelessWidget {
  final BookingModel booking;

  const BillSummarySection({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bill Summary',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 10),
        _row('Requirement Cost', '₹${booking.requirementCost.toStringAsFixed(0)}'),
        const SizedBox(height: 6),
        _row('Convenience fee', '₹${booking.convenienceFee.toStringAsFixed(0)}'),
        const SizedBox(height: 6),
        _row('Platform fee', '₹${booking.platformFee.toStringAsFixed(0)}'),
        const SizedBox(height: 6),
        _row('GST (${booking.gstPercent.toInt()}%)', '₹${booking.gstAmount.toStringAsFixed(2)}'),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColors.divider, height: 1),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Cost',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text('₹${booking.total.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ],
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
      ],
    );
  }
}

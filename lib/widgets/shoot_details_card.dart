import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'section_card.dart';

class ShootDetailsCard extends StatelessWidget {
  final String date;
  final String time;
  final String address;

  const ShootDetailsCard({
    super.key,
    required this.date,
    required this.time,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Shoot Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.buttonBlue),
              const SizedBox(width: 6),
              Text(date, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
              const SizedBox(width: 20),
              const Icon(Icons.access_time_rounded, size: 18, color: AppColors.buttonBlue),
              const SizedBox(width: 6),
              Text(time, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_rounded, size: 18, color: AppColors.buttonBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  address,
                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

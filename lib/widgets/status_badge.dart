import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/booking_model.dart';

class StatusBadge extends StatelessWidget {
  final BookingStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String get _label {
    switch (status) {
      case BookingStatus.requested: return 'Pending';
      case BookingStatus.accepted:  return 'Accepted';
      case BookingStatus.confirmed: return 'Confirmed';
      case BookingStatus.completed: return 'Completed';
      case BookingStatus.cancelled: return 'Cancelled';
    }
  }

  Color get _color {
    switch (status) {
      case BookingStatus.requested: return AppColors.statusPending;
      case BookingStatus.accepted:  return AppColors.statusAccepted;
      case BookingStatus.confirmed: return AppColors.statusConfirmed;
      case BookingStatus.completed: return AppColors.statusCompleted;
      case BookingStatus.cancelled: return AppColors.statusCancelled;
    }
  }
}

class CustomBadge extends StatelessWidget {
  final String label;
  final Color color;

  const CustomBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/shoot_details_card.dart';
import '../../widgets/section_card.dart';
import '../../widgets/bill_summary_section.dart';
import '../../widgets/provider_avatar.dart';
import '../../widgets/app_dialog.dart';
import '../../services/api_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final BookingModel booking;
  const OrderDetailsScreen({super.key, required this.booking});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _cancelling = false;

  BookingModel get booking => widget.booking;

  @override
  Widget build(BuildContext context) {
    final hasCta = booking.status != BookingStatus.cancelled && booking.status != BookingStatus.confirmed;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Bookings'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopCard(context),
                  const SizedBox(height: 14),
                  ShootDetailsCard(
                    date: booking.shootDate,
                    time: booking.shootTime,
                    address: booking.shootAddress,
                  ),
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Your Requirement',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: booking.requirements
                          .map((r) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• ', style: TextStyle(color: AppColors.textSecondary)),
                                    Expanded(
                                      child: Text(r,
                                          style: const TextStyle(
                                              fontSize: 13, color: AppColors.textSecondary)),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  if (booking.status != BookingStatus.requested && booking.status != BookingStatus.cancelled) ...[
                    const SizedBox(height: 14),
                    BillSummarySection(booking: booking),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          if (hasCta) _buildFixedCta(context),
        ],
      ),
    );
  }

  Widget _buildTopCard(BuildContext context) {
    final hasStudio = booking.studio != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (hasStudio) ...[
              ProviderAvatar(radius: 20, imageUrl: booking.studio!.imageUrl, name: booking.studio!.name),
              const SizedBox(width: 10),
              Expanded(
                child: Text(booking.studio!.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ] else
              const Expanded(
                child: Text('Order Requested',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            StatusBadge(status: booking.status),
          ],
        ),
        if (hasStudio) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                  context, AppRoutes.brandProfile, arguments: booking.studio),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonBlue,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('View Profile',
                  style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text('Booked on: ${booking.bookedOn}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildFixedCta(BuildContext context) {
    Widget btn(String label, VoidCallback? onPressed) => SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonBlue,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.white, fontWeight: FontWeight.w500, fontSize: 14)),
          ),
        );

    Widget? ctaChild;
    switch (booking.status) {
      case BookingStatus.requested:
        ctaChild = btn(
          _cancelling ? 'Cancelling...' : 'Cancel Request',
          _cancelling ? null : () => _cancelRequest(context),
        );
        break;
      case BookingStatus.accepted:
        ctaChild = btn('Make Payment',
            () => Navigator.pushNamed(context, AppRoutes.makePayment, arguments: booking));
        break;
      case BookingStatus.confirmed:
      case BookingStatus.cancelled:
        return const SizedBox.shrink();
      case BookingStatus.completed:
        ctaChild = btn('Submit Feedback', () => FeedbackFormDialog.show(context));
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      child: ctaChild,
    );
  }

  Future<void> _cancelRequest(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: const Text('Are you sure you want to cancel this booking request?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFD32F2F)),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _cancelling = true);
    try {
      await ApiService.cancelBooking(booking.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully'), backgroundColor: Color(0xFF2E7D32)),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFD32F2F)),
      );
    }
  }
}

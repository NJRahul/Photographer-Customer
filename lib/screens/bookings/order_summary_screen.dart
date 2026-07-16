import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/shoot_details_card.dart';
import '../../widgets/section_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/app_dialog.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';

class OrderSummaryScreen extends StatelessWidget {
  final BookingModel booking;
  const OrderSummaryScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Order Summary'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                                    const Text('• ',
                                        style: TextStyle(color: AppColors.textSecondary)),
                                    Expanded(
                                      child: Text(r,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textSecondary)),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _FixedCta(
            child: PrimaryButton(
              label: 'Submit Request',
              onPressed: () => _onSubmit(context),
            ),
          ),
        ],
      ),
    );
  }

  void _onSubmit(BuildContext context) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: AppColors.buttonBlue)),
    );
    try {
      await ApiService.createBooking({
        'customerId': Session.customerId,
        'customerName': Session.customerName,
        'customerPhone': Session.customerPhone,
        'category': booking.category,
        'shootDate': booking.shootDate,
        'shootTime': booking.shootTime,
        'shootAddress': booking.shootAddress,
        'bookedOn': booking.bookedOn,
        'requirements': booking.requirements,
        'requirementCost': booking.requirementCost,
        'convenienceFee': booking.convenienceFee,
        'platformFee': booking.platformFee,
        'gstPercent': booking.gstPercent,
        'total': booking.total,
        'selectedServices': booking.selectedServices,
        'selectedAddons': booking.selectedAddons,
      });
      if (!context.mounted) return;
      Navigator.pop(context); // dismiss loading
      OrderConfirmationDialog.show(
        context,
        orderId: booking.id,
        onViewBookings: () => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (_) => false,
          arguments: {'tab': 1},
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // dismiss loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit: ${e.toString()}'), backgroundColor: const Color(0xFFD32F2F)),
      );
    }
  }
}

class _FixedCta extends StatelessWidget {
  final Widget child;
  const _FixedCta({required this.child});

  @override
  Widget build(BuildContext context) {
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
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      child: child,
    );
  }
}

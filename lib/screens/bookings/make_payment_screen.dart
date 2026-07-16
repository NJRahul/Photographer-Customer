import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../widgets/shoot_details_card.dart';
import '../../widgets/provider_avatar.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';

class MakePaymentScreen extends StatefulWidget {
  final BookingModel booking;
  const MakePaymentScreen({super.key, required this.booking});

  @override
  State<MakePaymentScreen> createState() => _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  final _promoController = TextEditingController();
  double _discount = 0;
  bool _validatingCoupon = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    final code = _promoController.text.trim();
    if (code.isEmpty) return;
    setState(() => _validatingCoupon = true);
    try {
      final result = await ApiService.validateCoupon(code, widget.booking.total, category: widget.booking.category);
      if (!mounted) return;
      setState(() {
        _discount = (result['discount'] as num).toDouble();
        _validatingCoupon = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] as String), backgroundColor: const Color(0xFF2E7D32)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() { _discount = 0; _validatingCoupon = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFD32F2F)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _GradientHeader(title: 'Make Payment', topPadding: top),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (b.studio != null) ...[
                    Row(
                      children: [
                        ProviderAvatar(
                          radius: 18,
                          imageUrl: b.studio!.imageUrl,
                          name: b.studio!.name,
                          rounded: false,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          b.studio!.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  ShootDetailsCard(
                    date: b.shootDate,
                    time: b.shootTime,
                    address: b.shootAddress,
                  ),
                  const SizedBox(height: 14),
                  _RequirementCard(requirements: b.requirements),
                  const SizedBox(height: 16),
                  _PromoSection(
                    controller: _promoController,
                    applied: _discount > 0,
                    validating: _validatingCoupon,
                    onApply: _applyPromo,
                  ),
                  const SizedBox(height: 16),
                  _BillSummaryCard(booking: b, discount: _discount),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _BottomCta(booking: b, discount: _discount),
        ],
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  final String title;
  final double topPadding;

  const _GradientHeader({required this.title, required this.topPadding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF111111), Color(0xFF313131)],
        ),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 18),
              onPressed: () => Navigator.maybePop(context),
            ),
            const Expanded(
              child: Text(
                'Make Payment',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementCard extends StatelessWidget {
  final List<String> requirements;
  const _RequirementCard({required this.requirements});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sectionBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Requirement',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          ...requirements.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary)),
                    Expanded(
                      child: Text(
                        r,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _PromoSection extends StatelessWidget {
  final TextEditingController controller;
  final bool applied;
  final bool validating;
  final VoidCallback onApply;

  const _PromoSection({
    required this.controller,
    required this.applied,
    required this.validating,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Promo Code',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.sectionBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Enter Promo Code',
                    hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    isDense: true,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(4),
                child: ElevatedButton(
                  onPressed: validating ? null : onApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: validating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white),
                        )
                      : const Text(
                          'Apply',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        if (applied) ...[
          const SizedBox(height: 6),
          const Text(
            'Promo Code Applied!',
            style: TextStyle(
              color: AppColors.promoGreen,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}

class _BillSummaryCard extends StatelessWidget {
  final BookingModel booking;
  final double discount;
  const _BillSummaryCard({required this.booking, required this.discount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bill Summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _billRow('Requirement Cost',
              '₹${booking.requirementCost.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _billRow('Convenience fee',
              '₹${booking.convenienceFee.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _billRow('Platform fee',
              '₹${booking.platformFee.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _billRow(
              'GST (${booking.gstPercent.toInt()}%)',
              '₹${booking.gstAmount.toStringAsFixed(2)}'),
          if (discount > 0) ...[
            const SizedBox(height: 6),
            _billRow('Discount', '-₹${discount.toStringAsFixed(0)}',
                valueColor: const Color(0xFF2E7D32)),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.divider, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Cost',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${(booking.total - discount).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}

class _BottomCta extends StatelessWidget {
  final BookingModel booking;
  final double discount;
  const _BottomCta({required this.booking, required this.discount});

  @override
  Widget build(BuildContext context) {
    final discountedTotal = booking.total - discount;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.choosePayment,
            arguments: booking,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonBlue,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                  color: AppColors.white, fontSize: 14),
              children: [
                TextSpan(
                  text: '₹${discountedTotal.toStringAsFixed(2)} – ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(
                  text: 'Choose Payment',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

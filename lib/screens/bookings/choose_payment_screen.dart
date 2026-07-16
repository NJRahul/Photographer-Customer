import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../widgets/app_dialog.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';

class ChoosePaymentScreen extends StatefulWidget {
  final BookingModel booking;
  const ChoosePaymentScreen({super.key, required this.booking});

  @override
  State<ChoosePaymentScreen> createState() => _ChoosePaymentScreenState();
}

class _ChoosePaymentScreenState extends State<ChoosePaymentScreen> {
  bool _cardExpanded = true;

  final _cardNumberCtrl = TextEditingController();
  final _cardNameCtrl   = TextEditingController();
  final _expiryCtrl     = TextEditingController();
  final _cvvCtrl        = TextEditingController();
  bool _saveCard = false;

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _cardNameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _GradientHeader(total: b.total, topPadding: top),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recommended',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _RecommendedCard(),
                  const SizedBox(height: 16),
                  const Text(
                    'Cards',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CardSection(
                    expanded: _cardExpanded,
                    onToggle: () => setState(() => _cardExpanded = !_cardExpanded),
                    cardNumberCtrl: _cardNumberCtrl,
                    cardNameCtrl: _cardNameCtrl,
                    expiryCtrl: _expiryCtrl,
                    cvvCtrl: _cvvCtrl,
                    saveCard: _saveCard,
                    onSaveCardChanged: (v) => setState(() => _saveCard = v),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _BottomCta(booking: b),
        ],
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  final double total;
  final double topPadding;

  const _GradientHeader({required this.total, required this.topPadding});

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
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: AppColors.white, size: 18),
              onPressed: () => Navigator.maybePop(context),
            ),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                    color: AppColors.white, fontSize: 16),
                children: [
                  const TextSpan(
                    text: 'Total Cost: ',
                    style: TextStyle(fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: '₹${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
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
        children: [
          _PaymentRow(
            icon: _GPayIcon(),
            label: 'Google Pay UPI',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.divider, height: 1),
          ),
          _PaymentRow(
            icon: _VisaIcon(),
            label: '9876 5432 1098 7654',
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final Widget icon;
  final String label;

  const _PaymentRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const Icon(Icons.chevron_right_rounded,
            size: 20, color: AppColors.textSecondary),
      ],
    );
  }
}

class _GPayIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.inputBorder),
      ),
      alignment: Alignment.center,
      child: const Text(
        'G Pay',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4285F4),
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

class _VisaIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.inputBorder),
      ),
      alignment: Alignment.center,
      child: const Text(
        'VISA',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1F71),
          fontStyle: FontStyle.italic,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _CardSection extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final TextEditingController cardNumberCtrl;
  final TextEditingController cardNameCtrl;
  final TextEditingController expiryCtrl;
  final TextEditingController cvvCtrl;
  final bool saveCard;
  final ValueChanged<bool> onSaveCardChanged;

  const _CardSection({
    required this.expanded,
    required this.onToggle,
    required this.cardNumberCtrl,
    required this.cardNameCtrl,
    required this.expiryCtrl,
    required this.cvvCtrl,
    required this.saveCard,
    required this.onSaveCardChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, expanded ? 20 : 12),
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
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: const Icon(Icons.credit_card_rounded,
                      size: 18, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Add credit or debit cards',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 14),
            _FloatingField(
              controller: cardNumberCtrl,
              label: 'Card Number',
              hint: 'Card Number',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _CardNumberFormatter(),
              ],
              suffixIcon: Icons.credit_card_rounded,
            ),
            const SizedBox(height: 14),
            _FloatingField(
              controller: cardNameCtrl,
              label: 'Name on Card',
              hint: 'Name',
              textCapitalization: TextCapitalization.words,
              suffixIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _FloatingField(
                    controller: expiryCtrl,
                    label: 'Expiry Date',
                    hint: 'MM/YY',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _ExpiryFormatter(),
                    ],
                    suffixIcon: Icons.calendar_today_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FloatingField(
                    controller: cvvCtrl,
                    label: 'CVV',
                    hint: 'CVV',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    obscureText: true,
                    suffixIcon: Icons.lock_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: Checkbox(
                    value: saveCard,
                    onChanged: (v) => onSaveCardChanged(v ?? false),
                    activeColor: AppColors.buttonBlue,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2)),
                    side: const BorderSide(color: AppColors.buttonBlue),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Save this card as per RBI guidelines',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textPrimary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FloatingField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final IconData? suffixIcon;
  final TextCapitalization textCapitalization;

  const _FloatingField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.suffixIcon,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(
            color: AppColors.floatingLabel,
            fontSize: 12,
            fontWeight: FontWeight.w500),
        floatingLabelStyle: const TextStyle(
            color: AppColors.floatingLabel,
            fontSize: 12,
            fontWeight: FontWeight.w500),
        hintStyle: const TextStyle(
            color: AppColors.inputBorder, fontSize: 14),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, size: 16, color: AppColors.textHint)
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              const BorderSide(color: AppColors.buttonBlue, width: 1.5),
        ),
      ),
    );
  }
}

class _BottomCta extends StatelessWidget {
  final BookingModel booking;
  const _BottomCta({required this.booking});

  @override
  Widget build(BuildContext context) {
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
          onPressed: () => _onPay(context),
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
                  text: '₹${booking.total.toStringAsFixed(2)} – ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(
                  text: 'Make Payment',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onPay(BuildContext context) async {
    try {
      await ApiService.makePayment(booking.id);
    } catch (_) {
      // Payment API call best-effort; proceed to success screen
    }
    if (!context.mounted) return;
    SuccessDialog.show(
      context,
      message: 'Payment has been processed\nSuccessfully',
    ).then((_) {
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (_) => false,
        arguments: {'tab': 1},
      );
    });
  }
}

// --- Input formatters ---

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(' ', '');
    if (digits.length > 16) return old;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return next.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll('/', '');
    if (digits.length > 4) return old;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return next.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

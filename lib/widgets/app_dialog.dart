import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'primary_button.dart';
import 'star_rating.dart';

// ---------- Cancel Confirm Dialog ----------
class CancelRequestDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const CancelRequestDialog({super.key, required this.onConfirm});

  static Future<void> show(BuildContext context, VoidCallback onConfirm) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => CancelRequestDialog(onConfirm: onConfirm),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52, height: 52,
              decoration: const BoxDecoration(color: AppColors.statusCancelled, shape: BoxShape.circle),
              child: const Icon(Icons.priority_high_rounded, color: AppColors.white, size: 28),
            ),
            const SizedBox(height: 16),
            const Text('Do you want to', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            const Text('Cancel Request?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      side: const BorderSide(color: AppColors.cardBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Yes', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('No', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Feedback Form Dialog ----------
class FeedbackFormDialog extends StatefulWidget {
  final bool readOnly;
  final int initialRating;
  final String initialComment;

  const FeedbackFormDialog({
    super.key,
    this.readOnly = false,
    this.initialRating = 4,
    this.initialComment = '',
  });

  static Future<void> show(BuildContext context, {bool readOnly = false}) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => FeedbackFormDialog(
        readOnly: readOnly,
        initialRating: 4,
        initialComment: readOnly
            ? '"Exceptional service! The photos were came out really good. Photographer was so professional.'
            : '',
      ),
    );
  }

  @override
  State<FeedbackFormDialog> createState() => _FeedbackFormDialogState();
}

class _FeedbackFormDialogState extends State<FeedbackFormDialog> {
  late int _rating;
  late TextEditingController _commentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
    _commentController = TextEditingController(text: widget.initialComment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Service Rating',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                if (!widget.readOnly)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                  ),
                if (widget.readOnly)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            widget.readOnly
                ? StarRating(rating: _rating.toDouble(), size: 30)
                : InteractiveStarRating(
                    initialRating: _rating,
                    onChanged: (r) => setState(() => _rating = r),
                  ),
            const SizedBox(height: 16),
            const Text('Comments',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.sectionBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: TextField(
                controller: _commentController,
                readOnly: widget.readOnly,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(10),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (!widget.readOnly) ...[
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Submit',
                isLoading: _isLoading,
                onPressed: () async {
                  setState(() => _isLoading = true);
                  await Future.delayed(const Duration(seconds: 1));
                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                  // ignore: use_build_context_synchronously
                  SuccessDialog.show(context, message: 'Feedback has been submitted\nSuccessfully');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------- Success Dialog ----------
class SuccessDialog extends StatelessWidget {
  final String message;

  const SuccessDialog({super.key, required this.message});

  static Future<void> show(BuildContext context, {required String message}) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => SuccessDialog(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) Navigator.pop(context);
    });
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: AppColors.statusConfirmed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.statusConfirmed, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary, height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Order Confirmation Dialog ----------
class OrderConfirmationDialog extends StatelessWidget {
  final String orderId;
  final VoidCallback onViewBookings;

  const OrderConfirmationDialog({
    super.key,
    required this.orderId,
    required this.onViewBookings,
  });

  static Future<void> show(
    BuildContext context, {
    required String orderId,
    required VoidCallback onViewBookings,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => OrderConfirmationDialog(
        orderId: orderId,
        onViewBookings: onViewBookings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated-looking layered circles
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(
                color: AppColors.statusConfirmed.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.statusConfirmed.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: AppColors.statusConfirmed, size: 36),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Request Submitted!',
              style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "We'll find the best photographer\nfor your event.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary, height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.sectionBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      size: 15, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Order ID: $orderId',
                    style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onViewBookings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonBlue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: const Text(
                  'View My Bookings',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

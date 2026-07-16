import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/studio_avatar.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.fetchBookings(Session.customerId!);
      if (mounted) setState(() { _notifications = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Notifications'),
          if (_loading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.buttonBlue),
              ),
            )
          else if (_notifications.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_outlined,
                        size: 52,
                        color: AppColors.textHint.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    const Text('No notifications yet',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                itemBuilder: (_, i) {
                  final b = _notifications[i];
                  return _NotifCard(booking: b, seed: i);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final int seed;

  const _NotifCard({required this.booking, required this.seed});

  String get _statusLabel {
    switch (booking['status'] as String? ?? '') {
      case 'requested':  return 'Booking Submitted';
      case 'accepted':   return 'Booking Accepted';
      case 'confirmed':  return 'Payment Confirmed';
      case 'completed':  return 'Shoot Completed';
      case 'cancelled':  return 'Booking Cancelled';
      case 'rejected':   return 'Booking Rejected';
      default:           return 'Status Updated';
    }
  }

  Color get _statusColor {
    switch (booking['status'] as String? ?? '') {
      case 'requested':  return AppColors.statusPending;
      case 'accepted':   return AppColors.statusAccepted;
      case 'confirmed':  return AppColors.statusConfirmed;
      case 'completed':  return AppColors.statusCompleted;
      case 'cancelled':  return AppColors.statusCancelled;
      case 'rejected':   return AppColors.statusCancelled;
      default:           return AppColors.buttonBlue;
    }
  }

  dynamic get _timestamp {
    switch (booking['status'] as String? ?? '') {
      case 'accepted':  return booking['acceptedAt'];
      case 'confirmed': return booking['paidAt'] ?? booking['acceptedAt'];
      case 'completed': return booking['completedAt'];
      case 'cancelled': return booking['cancelledAt'];
      case 'rejected':  return booking['rejectedAt'];
      default:          return booking['createdAt'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final studioName = booking['photographerName'] as String? ?? 'Studio';
    final category   = booking['category'] as String? ?? '';
    final dateStr    = _timestamp != null
        ? _formatDate(_timestamp)
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), blurRadius: 6),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudioAvatar(radius: 22, seed: seed),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  studioName,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: _statusColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusLabel,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const StarRating(rating: 4.8, size: 14),
              const SizedBox(width: 6),
              const Text('4.8',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary)),
              if (category.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text('• $category',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary)),
              ],
            ],
          ),
          if (dateStr.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(dateStr,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch((ts as num).toInt());
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]}, ${dt.year}';
  }
}

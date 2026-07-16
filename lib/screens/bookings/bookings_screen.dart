import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/booking_card.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _tab = 0;
  List<BookingModel> _bookings = [];
  bool _loading = true;

  List<BookingModel> get _requested =>
      _bookings.where((b) => b.status == BookingStatus.requested || b.status == BookingStatus.accepted).toList();
  List<BookingModel> get _confirmed =>
      _bookings.where((b) => b.status == BookingStatus.confirmed).toList();
  List<BookingModel> get _closed => _bookings
      .where((b) => b.status == BookingStatus.completed || b.status == BookingStatus.cancelled)
      .toList();

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() => _loading = true);
    try {
      final id = Session.customerId;
      if (id == null) { setState(() => _loading = false); return; }
      final raw = await ApiService.fetchBookings(id);
      final bookings = raw.map((j) => BookingModel.fromJson(j)).toList();
      if (mounted) setState(() { _bookings = bookings; _loading = false; });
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
          const InnerPageHeader(title: 'Bookings'),
          _buildTabBar(),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.buttonBlue)))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchBookings,
                color: AppColors.buttonBlue,
                child: IndexedStack(
                  index: _tab,
                  children: [
                    _BookingList(bookings: _requested, onTap: _goToDetails),
                    _BookingList(bookings: _confirmed, onTap: _goToDetails),
                    _BookingList(bookings: _closed,    onTap: _goToDetails),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    const labels = ['Requested', 'Confirmed', 'Closed'];
    return Container(
      color: AppColors.background,
      height: 44,
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = _tab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    right: i < labels.length - 1
                        ? const BorderSide(color: AppColors.cardBorder, width: 1)
                        : BorderSide.none,
                    bottom: const BorderSide(color: AppColors.divider, width: 1),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active ? AppColors.buttonBlue : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _goToDetails(BookingModel b) =>
      Navigator.pushNamed(context, AppRoutes.orderDetails, arguments: b)
          .then((_) => _fetchBookings());
}

class _BookingList extends StatelessWidget {
  final List<BookingModel> bookings;
  final ValueChanged<BookingModel> onTap;
  const _BookingList({required this.bookings, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('No bookings', style: TextStyle(color: AppColors.textSecondary))),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (_, i) => BookingCard(booking: bookings[i], onViewDetails: () => onTap(bookings[i])),
    );
  }
}

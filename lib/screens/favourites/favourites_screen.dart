import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/studio_avatar.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  static final _studios = [
    const StudioModel(name: 'Pixel Perfect Studios', logoAsset: '', rating: 5.0, since: '2022'),
    const StudioModel(name: 'We Capture Studio', logoAsset: '', rating: 4.5, since: '2020'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Favourites'),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _studios.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: AppColors.cardBorder),
                itemBuilder: (context, i) => _StudioRow(
                  studio: _studios[i],
                  seed: i,
                  onTap: () => Navigator.pushNamed(
                      context, AppRoutes.brandProfile, arguments: _studios[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioRow extends StatelessWidget {
  final StudioModel studio;
  final int seed;
  final VoidCallback onTap;

  const _StudioRow({required this.studio, required this.seed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            StudioAvatar(radius: 20, seed: seed),
            const SizedBox(width: 12),
            Expanded(
              child: Text(studio.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

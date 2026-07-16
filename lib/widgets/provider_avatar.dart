import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ProviderAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double radius;
  final bool rounded;

  const ProviderAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.radius = 20,
    this.rounded = true,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final borderRadius = BorderRadius.circular(rounded ? radius : 6);
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: (url != null && url.isNotEmpty)
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.buttonBlue.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'P',
        style: TextStyle(
          fontSize: radius * 0.75,
          fontWeight: FontWeight.w700,
          color: AppColors.buttonBlue,
        ),
      ),
    );
  }
}

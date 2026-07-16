import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class InnerPageHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  final Color backgroundColor;

  const InnerPageHeader({
    super.key,
    required this.title,
    this.action,
    this.backgroundColor = AppColors.headerBg,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final trailing = action;
    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: EdgeInsets.only(top: top),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 20),
              onPressed: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            // ignore: use_null_aware_elements
            if (trailing != null) trailing,
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

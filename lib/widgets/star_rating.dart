import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final bool interactive;
  final ValueChanged<int>? onRatingChanged;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 22,
    this.interactive = false,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.floor();
        final half = !filled && i < rating;
        return GestureDetector(
          onTap: interactive ? () => onRatingChanged?.call(i + 1) : null,
          child: Icon(
            filled ? Icons.star_rounded : (half ? Icons.star_half_rounded : Icons.star_outline_rounded),
            color: (filled || half) ? AppColors.starYellow : AppColors.cardBorder,
            size: size,
          ),
        );
      }),
    );
  }
}

class InteractiveStarRating extends StatefulWidget {
  final int initialRating;
  final ValueChanged<int> onChanged;

  const InteractiveStarRating({super.key, this.initialRating = 0, required this.onChanged});

  @override
  State<InteractiveStarRating> createState() => _InteractiveStarRatingState();
}

class _InteractiveStarRatingState extends State<InteractiveStarRating> {
  late int _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return GestureDetector(
          onTap: () {
            setState(() => _rating = i + 1);
            widget.onChanged(i + 1);
          },
          child: Icon(
            i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
            color: i < _rating ? AppColors.starYellow : AppColors.cardBorder,
            size: 32,
          ),
        );
      }),
    );
  }
}

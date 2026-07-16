import 'package:flutter/material.dart';
import 'dart:math' as math;

class StudioAvatar extends StatelessWidget {
  final double radius;
  final int seed;

  const StudioAvatar({super.key, this.radius = 20, this.seed = 0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: CustomPaint(painter: _AvatarPainter(seed: seed)),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  final int seed;
  static const _palettes = [
    [Color(0xFFE53935), Color(0xFFFDD835), Color(0xFF43A047), Color(0xFF1E88E5)],
    [Color(0xFF8E24AA), Color(0xFFFB8C00), Color(0xFF00ACC1), Color(0xFF6D4C41)],
    [Color(0xFFD81B60), Color(0xFF039BE5), Color(0xFF7CB342), Color(0xFFFFB300)],
  ];

  const _AvatarPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final colors = _palettes[seed % _palettes.length];
    final sweepAngle = (math.pi * 2) / colors.length;

    final clipPath = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    canvas.clipPath(clipPath);

    for (int i = 0; i < colors.length; i++) {
      final paint = Paint()..color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2 + sweepAngle * i,
        sweepAngle,
        true,
        paint,
      );
    }

    // White divider lines
    final dividerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    for (int i = 0; i < colors.length; i++) {
      final angle = -math.pi / 2 + sweepAngle * i;
      canvas.drawLine(
        center,
        Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle)),
        dividerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

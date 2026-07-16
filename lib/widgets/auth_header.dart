import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  // Positions taken from Figma auth-header BG frame (360×144)
  // Order matches icon_sq_1–6 from the home page header
  static const _squares = [
    _Sq(27.0,  52.2, -15.0,  Color(0xFF3E93E8), Color(0xFF79BCFF), 'assets/images/icon_sq_1.svg'),
    _Sq(310.1, 46.2,  15.0,  Color(0xFFB15EFD), Color(0xFF79BCFF), 'assets/images/icon_sq_2.svg'),
    _Sq(36.5,  89.5,  15.0,  Color(0xFFB15EFD), Color(0xFF79BCFF), 'assets/images/icon_sq_3.svg'),
    _Sq(300.3, 95.7, -15.0,  Color(0xFF3E93E8), Color(0xFF79BCFF), 'assets/images/icon_sq_4.svg'),
    _Sq(73.0, 104.2,  -7.97, Color(0xFF0068FF), Color(0xFF5FD8D2), 'assets/images/icon_sq_5.svg'),
    _Sq(263.3, 101.2,  7.97, Color(0xFF0068FF), Color(0xFF9EF892), 'assets/images/icon_sq_6.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final s   = MediaQuery.of(context).size.width / 360.0;
    const bgH = 144.0;

    return SizedBox(
      width: double.infinity,
      height: bgH * s + top,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Same dark gradient as the Home header
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.87, 0.77),
                  end: Alignment(-0.87, -0.77),
                  colors: [Color(0xFF111111), Color(0xFF313131)],
                ),
              ),
            ),
          ),

          // Centre decorative SVG — horizontally centred in the frame
          Positioned(
            left:  0,
            right: 0,
            top:   top + 27 * s,
            child: Center(
              child: SvgPicture.asset(
                'assets/images/header_decor_center.svg',
                width:  119 * s,
                height: 98.76 * s,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // 6 floating icon squares at 15% opacity (same assets & gradients as Home)
          for (final sq in _squares)
            Positioned(
              left: sq.x * s,
              top:  top + sq.y * s,
              child: Opacity(
                opacity: 0.15,
                child: Transform.rotate(
                  angle: sq.angleDeg * math.pi / 180,
                  child: Container(
                    width:  24 * s,
                    height: 24 * s,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end:   Alignment.bottomLeft,
                        colors: [sq.g1, sq.g2],
                      ),
                      borderRadius: BorderRadius.circular(6 * s),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        sq.imagePath,
                        width:  13 * s,
                        height: 13 * s,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Title + subtitle — left side, clear of the decorative area
          Positioned(
            left:  16 * s,
            top:   top + 56 * s,
            right: 140 * s,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color:      Colors.white,
                    fontSize:   18 * s,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  subtitle,
                  style: TextStyle(
                    color:      Colors.white.withValues(alpha: 0.7),
                    fontSize:   12 * s,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sq {
  final double x, y, angleDeg;
  final Color g1, g2;
  final String imagePath;
  const _Sq(this.x, this.y, this.angleDeg, this.g1, this.g2, this.imagePath);
}

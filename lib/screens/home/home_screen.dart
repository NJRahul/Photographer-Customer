import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const _testimonials = [
    _TestimonialData(
      text:
          'It was easy to book a photographer from the mobile app and the photographer was so professional and made our day special.',
      name: 'John Peter',
      since: 'user since 2022',
      rating: 5.0,
    ),
    _TestimonialData(
      text:
          'Amazing experience! The photos turned out absolutely beautiful and the photographer was very patient and creative with every shot.',
      name: 'Priya Sharma',
      since: 'user since 2023',
      rating: 5.0,
    ),
    _TestimonialData(
      text:
          'Highly professional service. Booking was seamless and the team captured every precious moment perfectly at our wedding event.',
      name: 'Arjun Mehta',
      since: 'user since 2021',
      rating: 4.0,
    ),
    _TestimonialData(
      text:
          'Rudimax Studio exceeded all my expectations. The corporate shoot was well organized and the final photos were outstanding quality.',
      name: 'Kavitha Raj',
      since: 'user since 2023',
      rating: 5.0,
    ),
  ];

  List<Map<String, dynamic>> _apiCategories = [];
  List<Map<String, dynamic>> _banners = [];
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;
  Timer? _bannerTimer;
  String? _selectedLocation;


  // x, y, angleDeg match Figma 360-pt coordinates; gradient colors from Figma
  static const _iconSquares = [
    _IconSquare(27.0, 131.8, -15.0,
        Color(0xFF3E93E8), Color(0xFF79BCFF), 'assets/images/icon_sq_1.svg'),
    _IconSquare(303.9, 132.0, 15.0,
        Color(0xFFB15EFD), Color(0xFF79BCFF), 'assets/images/icon_sq_2.svg'),
    _IconSquare(30.3, 175.3, 15.0,
        Color(0xFFB15EFD), Color(0xFF79BCFF), 'assets/images/icon_sq_3.svg'),
    _IconSquare(300.3, 175.3, -15.0,
        Color(0xFF3E93E8), Color(0xFF79BCFF), 'assets/images/icon_sq_4.svg'),
    _IconSquare(73.0, 186.7, -7.97,
        Color(0xFF0068FF), Color(0xFF5FD8D2), 'assets/images/icon_sq_5.svg'),
    _IconSquare(260.0, 187.0, 7.97,
        Color(0xFF0068FF), Color(0xFF9EF892), 'assets/images/icon_sq_6.svg'),
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadBanners();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await ApiService.fetchCategories();
      if (mounted) setState(() => _apiCategories = cats);
    } catch (_) {}
  }

  Future<void> _loadBanners() async {
    try {
      final all = await ApiService.fetchBanners();
      final active = all.where((b) => b['active'] != false && (b['imageUrl'] as String?)?.isNotEmpty == true).toList();
      if (mounted) {
        setState(() => _banners = active);
        _startBannerTimer();
      }
    } catch (_) {}
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    if (_banners.length <= 1) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _prevPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_currentIndex < _testimonials.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeroWithSearch(context)),
          SliverToBoxAdapter(child: _buildCategories(context)),
          SliverToBoxAdapter(child: _buildTestimonials()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  // ─── Hero + Banner ───────────────────────────────────────────────────────────
  Widget _buildHeroWithSearch(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final sw = MediaQuery.of(context).size.width;
    final s = sw / 360.0;
    const headerH = 256.0;
    const bannerH = 150.0;
    const overlap = 22.0;

    final totalHeight = headerH * s + top - overlap + bannerH * s + 30;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Dark gradient header ──────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerH * s + top,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.87, 0.77),
                  end: Alignment(-0.87, -0.77),
                  colors: [Color(0xFF111111), Color(0xFF313131)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 100 * s,
                    top: top + 70 * s,
                    width: 160 * s,
                    height: 133 * s,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: SvgPicture.asset(
                        'assets/images/header_decor_center.svg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  for (final sq in _iconSquares)
                    _buildIconSquare(sq, s, top),
                  Positioned(
                    left: 16 * s,
                    top: top + 60 * s,
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Navigator.pushNamed(
                            context, AppRoutes.shootLocation);
                        if (result is String && result.isNotEmpty && mounted) {
                          setState(() => _selectedLocation = result);
                        }
                      },
                      child: SizedBox(
                        width: sw * 0.6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/icon_location.svg',
                                  width: 10 * s,
                                  height: 12 * s,
                                  colorFilter: const ColorFilter.mode(
                                      Colors.white, BlendMode.srcIn),
                                ),
                                SizedBox(width: 4 * s),
                                Text('Location',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10 * s,
                                      fontFamily: 'Poppins',
                                    )),
                              ],
                            ),
                            SizedBox(height: 2 * s),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _selectedLocation ?? 'Select location',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18 * s,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6 * s),
                                SvgPicture.asset(
                                  'assets/images/icon_dropdown.svg',
                                  width: 10 * s,
                                  height: 5 * s,
                                  colorFilter: const ColorFilter.mode(
                                      Colors.white, BlendMode.srcIn),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 16 * s,
                    top: top + 74 * s,
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.notification),
                      child: SvgPicture.asset(
                        'assets/images/icon_bell.svg',
                        width: 24 * s,
                        height: 24 * s,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: top + 136 * s,
                    child: _buildTagline(s),
                  ),
                ],
              ),
            ),
          ),

          // ── Banner carousel ───────────────────────────────────────────────
          Positioned(
            left: 16,
            right: 16,
            top: headerH * s + top - overlap,
            child: _buildBannerCarousel(s, bannerH),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerCarousel(double s, double bannerH) {
    const shadow = BoxShadow(
      color: Color(0x0F000000),
      offset: Offset(0, 4),
      blurRadius: 20,
    );

    if (_banners.isEmpty) {
      return Container(
        height: bannerH * s,
        decoration: BoxDecoration(
          color: const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [shadow],
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [shadow],
          ),
          child: SizedBox(
          height: bannerH * s,
          child: PageView.builder(
            controller: _bannerController,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _bannerIndex = i),
            itemBuilder: (_, i) {
              final url = _banners[i]['imageUrl'] as String? ?? '';
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFE0E0E0),
                    child: const Icon(Icons.image_outlined,
                        color: Color(0xFF9E9E9E), size: 36),
                  ),
                ),
              );
            },
          ),
          ),
        ),
        if (_banners.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_banners.length, (i) {
              final active = i == _bannerIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.buttonBlue
                      : const Color(0xFFCCCCCC),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildIconSquare(_IconSquare sq, double s, double top) {
    final size = 24.0 * s;
    return Positioned(
      left: sq.x * s,
      top: top + sq.y * s,
      child: Transform.rotate(
        angle: sq.angleDeg * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [sq.g1, sq.g2],
            ),
            borderRadius: BorderRadius.circular(6 * s),
          ),
          child: Center(
            child: SvgPicture.asset(
              sq.imagePath,
              width: 13 * s,
              height: 13 * s,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  // Tagline: 3 lines per Figma, line 2 mixes ExtraLight + gradient SemiBold
  Widget _buildTagline(double s) {
    const gradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF9EF892), Color(0xFF3E93E8)],
      stops: [0.531, 0.904],
    );

    TextStyle plain(double size) => TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: size,
          fontWeight: FontWeight.w200,
          height: 1.6,
        );

    TextStyle bold(double size) => TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: 1.6,
        );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Line 1 — ExtraLight white
          Text(
            'Looking for an professional to',
            textAlign: TextAlign.center,
            style: plain(14 * s),
          ),
          // Line 2 — "capture your " ExtraLight + "special day" gradient
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('capture your ', style: plain(14 * s)),
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (b) => gradient.createShader(b),
                child: Text('special day', style: bold(14 * s)),
              ),
            ],
          ),
          // Line 3 — gradient SemiBold
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (b) => gradient.createShader(b),
            child: Text('& other events',
                textAlign: TextAlign.center, style: bold(14 * s)),
          ),
        ],
      ),
    );
  }

  // ─── Categories ──────────────────────────────────────────────────────────────
  Widget _buildCategories(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text('Categories ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C2C2C),
                    fontFamily: 'Poppins',
                  )),
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (b) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF9EF892), Color(0xFF3E93E8)],
                  stops: [0.531, 0.904],
                ).createShader(b),
                child: const Text('Trending',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    )),
              ),
              const Spacer(),
              const Text('View All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3E93E8),
                    fontFamily: 'Poppins',
                  )),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _apiCategories.isEmpty ? 6 : _apiCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 11,
              crossAxisSpacing: 11,
              childAspectRatio: 102 / 136,
            ),
            itemBuilder: (context, i) {
              if (_apiCategories.isEmpty) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }
              final cat = _apiCategories[i];
              final name = cat['name'] as String;
              return _CategoryCard(
                name: name,
                imageUrl: cat['imageUrl'] as String?,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.requirementForm,
                  arguments: {'category': name, 'categoryId': cat['id']},
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ─── Testimonials ─────────────────────────────────────────────────────────────
  Widget _buildTestimonials() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('User Stories',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3E93E8),
                          fontFamily: 'Poppins',
                          height: 1.79,
                        )),
                    Text('What they have to',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2C),
                          fontFamily: 'Poppins',
                          height: 1.25,
                        )),
                    Text('said about us',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2C),
                          fontFamily: 'Poppins',
                          height: 1.25,
                        )),
                  ],
                ),
              ),
              // Left / right arrow buttons side by side (Figma layout)
              Row(
                children: [
                  _ArrowButton(
                    icon: Icons.chevron_left,
                    onTap: _prevPage,
                    enabled: _currentIndex > 0,
                  ),
                  const SizedBox(width: 8),
                  _ArrowButton(
                    icon: Icons.chevron_right,
                    onTap: _nextPage,
                    enabled: _currentIndex < _testimonials.length - 1,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 230,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _testimonials.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, i) =>
                  _TestimonialCard(data: _testimonials[i]),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_testimonials.length, (i) {
              final active = i == _currentIndex;
              return GestureDetector(
                onTap: () => _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.buttonBlue
                        : const Color(0xFFCCCCCC),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─── Data classes ─────────────────────────────────────────────────────────────

class _IconSquare {
  final double x, y, angleDeg;
  final Color g1, g2;
  final String imagePath;
  const _IconSquare(
      this.x, this.y, this.angleDeg, this.g1, this.g2, this.imagePath);
}

class _TestimonialData {
  final String text, name, since;
  final double rating;
  const _TestimonialData({
    required this.text,
    required this.name,
    required this.since,
    required this.rating,
  });
}

// ─── Category Card ────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.name,
    this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = (imageUrl != null && imageUrl!.isNotEmpty)
        ? Image.network(
            imageUrl!,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholder(),
          )
        : _placeholder();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              offset: Offset(0, 4),
              blurRadius: 16,
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: [
              Expanded(child: imageWidget),
              Container(
                width: double.infinity,
                height: 44,
                color: Colors.white,
                alignment: Alignment.center,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF2C2C2C),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _placeholder() => Container(
        color: const Color(0xFFE0E0E0),
        child: const Icon(Icons.image_outlined, color: Color(0xFF9E9E9E)),
      );
}

// ─── Testimonial Card ─────────────────────────────────────────────────────────

class _TestimonialCard extends StatelessWidget {
  final _TestimonialData data;
  const _TestimonialCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('"',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3E93E8),
                fontFamily: 'Poppins',
                height: 0.88,
              )),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              data.text,
              textAlign: TextAlign.justify,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Color(0xFF2C2C2C),
                fontFamily: 'Poppins',
                height: 1.9,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/testimonial_avatar.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.buttonBlue.withValues(alpha: 0.15),
                    child: const Icon(Icons.person,
                        size: 20, color: AppColors.buttonBlue),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5A5A5A),
                          fontFamily: 'Poppins',
                          height: 1.5,
                        )),
                    Text(data.since,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF808080),
                          fontFamily: 'Poppins',
                          height: 1.5,
                        )),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (i) {
                      final full = i < data.rating.floor();
                      final half =
                          !full && i < data.rating && data.rating % 1 >= 0.5;
                      return Icon(
                        full
                            ? Icons.star
                            : half
                                ? Icons.star_half
                                : Icons.star_border,
                        size: 14,
                        color: const Color(0xFFFFC107),
                      );
                    }),
                  ),
                  Text('${data.rating.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF808080),
                        fontFamily: 'Poppins',
                      )),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Arrow Button ─────────────────────────────────────────────────────────────

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _ArrowButton({
    required this.icon,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFEEEEEE),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.buttonBlue : const Color(0xFFBBBBBB),
        ),
      ),
    );
  }
}

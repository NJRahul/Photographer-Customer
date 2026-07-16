import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/star_rating.dart';
import '../../services/api_service.dart';

class BrandProfileScreen extends StatefulWidget {
  final StudioModel studio;
  const BrandProfileScreen({super.key, required this.studio});

  @override
  State<BrandProfileScreen> createState() => _BrandProfileScreenState();
}

class _BrandProfileScreenState extends State<BrandProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  int _mediaTab = 0;
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final id = widget.studio.photographerId;
    if (id.isEmpty) { setState(() => _loading = false); return; }
    try {
      final p = await ApiService.fetchPhotographerById(id);
      if (mounted) setState(() { _profile = p; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _name => _profile?['name'] as String? ?? widget.studio.name;
  String get _about => (_profile?['about'] as String? ?? _profile?['bio'] as String? ?? '').trim();
  double get _rating => (_profile?['rating'] as num?)?.toDouble() ?? widget.studio.rating;
  String? get _imageUrl => _profile?['imageUrl'] as String? ?? widget.studio.imageUrl;
  List<String> get _photos => (_profile?['portfolioPhotos'] as List?)?.map((e) => e.toString()).toList() ?? [];
  List<String> get _videos => (_profile?['portfolioVideos'] as List?)?.map((e) => e.toString()).toList() ?? [];
  List<dynamic> get _services => (_profile?['services'] as List?) ?? [];
  List<dynamic> get _addons => (_profile?['addons'] as List?) ?? [];

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context, top)),
          if (_loading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: AppColors.buttonBlue)),
            )
          else
            SliverToBoxAdapter(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double top) {
    return Container(
      color: AppColors.headerBg,
      padding: EdgeInsets.only(top: top),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(
                _isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: _isFav ? Colors.red : AppColors.buttonBlue,
                size: 24,
              ),
              onPressed: () => setState(() => _isFav = !_isFav),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Studio info row ─────────────────────────────────────────────
          Row(
            children: [
              _buildLogo(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        StarRating(rating: _rating, size: 15),
                        const SizedBox(width: 4),
                        Text(_rating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              Text('Since ${widget.studio.since}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),

          // ── About ───────────────────────────────────────────────────────
          const Text('About Us',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            _about.isNotEmpty
                ? _about
                : 'Capturing life\'s most precious moments with artistry and passion.',
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary, height: 1.6),
          ),
          const SizedBox(height: 16),

          // ── Media tabs ──────────────────────────────────────────────────
          Row(
            children: [
              _MediaTabBtn(
                  label: 'Photos (${_photos.length})',
                  icon: Icons.image_rounded,
                  selected: _mediaTab == 0,
                  onTap: () => setState(() => _mediaTab = 0)),
              const SizedBox(width: 20),
              _MediaTabBtn(
                  label: 'Videos (${_videos.length})',
                  icon: Icons.videocam_rounded,
                  selected: _mediaTab == 1,
                  onTap: () => setState(() => _mediaTab = 1)),
            ],
          ),
          const SizedBox(height: 12),

          // ── Media grid ──────────────────────────────────────────────────
          _mediaTab == 0 ? _buildPhotoGrid() : _buildVideoGrid(),
          const SizedBox(height: 16),

          // ── Services ────────────────────────────────────────────────────
          if (_services.isNotEmpty || _addons.isNotEmpty) ...[
            const Text('Services We Offer',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ..._services.map((s) => _ServiceRow(
                  name: s['name'] as String? ?? '',
                  icon: Icons.camera_alt_outlined,
                  color: AppColors.buttonBlue,
                )),
            ..._addons.map((a) => _ServiceRow(
                  name: a['name'] as String? ?? '',
                  icon: Icons.add_circle_outline,
                  color: const Color(0xFF7C4DFF),
                )),
            const SizedBox(height: 16),
          ],

          // ── Book Now ────────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.requirementForm,
                arguments: {'category': _profile?['categories']?.first ?? ''},
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonBlue,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Book Now',
                  style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    final url = _imageUrl;
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.sectionBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: (url != null && url.isNotEmpty)
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _logoFallback(),
              )
            : _logoFallback(),
      ),
    );
  }

  Widget _logoFallback() => Center(
        child: Text(
          _name.isNotEmpty ? _name[0].toUpperCase() : 'S',
          style: const TextStyle(
              fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.buttonBlue),
        ),
      );

  Widget _buildPhotoGrid() {
    if (_photos.isEmpty) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.sectionBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('No photos uploaded yet',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      );
    }

    final left  = _photos.asMap().entries.where((e) => e.key.isEven).map((e) => e.value).toList();
    final right = _photos.asMap().entries.where((e) => e.key.isOdd).map((e) => e.value).toList();

    Widget photo(String url) => Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: AppColors.sectionBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.broken_image_outlined, color: AppColors.textHint),
              ),
            ),
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: left.map(photo).toList())),
        const SizedBox(width: 6),
        Expanded(child: Column(children: right.map(photo).toList())),
      ],
    );
  }

  Widget _buildVideoGrid() {
    if (_videos.isEmpty) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.sectionBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('No videos uploaded yet',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      );
    }

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: _videos.map((url) => _VideoThumb(url: url)).toList(),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color color;
  const _ServiceRow({required this.name, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Text(name,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _VideoThumb extends StatelessWidget {
  final String url;
  const _VideoThumb({required this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.of(context).size.width - 54) / 2,
      height: 110,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 36),
        ],
      ),
    );
  }
}

class _MediaTabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _MediaTabBtn(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon,
              size: 16,
              color: selected ? AppColors.buttonBlue : AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                fontSize: 13,
                color: selected ? AppColors.buttonBlue : AppColors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              )),
        ],
      ),
    );
  }
}

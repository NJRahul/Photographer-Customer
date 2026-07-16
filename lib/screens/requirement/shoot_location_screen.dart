import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../theme/app_colors.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/primary_button.dart';

class ShootLocationScreen extends StatefulWidget {
  const ShootLocationScreen({super.key});

  @override
  State<ShootLocationScreen> createState() => _ShootLocationScreenState();
}

class _ShootLocationScreenState extends State<ShootLocationScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();

  static const _defaultCenter = LatLng(20.5937, 78.9629);

  LatLng? _selectedPin;
  List<Map<String, dynamic>> _suggestions = [];
  bool _loadingSuggestions = false;
  bool _loadingLocation = false;
  bool _confirming = false;
  String _selectedAddress = '';
  Timer? _debounce;

  @override
  void dispose() {
    _mapController.dispose();
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _loadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) { _showSnack('Location services are disabled.'); return; }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) { _showSnack('Location permission denied.'); return; }
      }
      if (permission == LocationPermission.deniedForever) { _showSnack('Location permission permanently denied.'); return; }
      final position = await Geolocator.getCurrentPosition();
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() => _selectedPin = latLng);
      _mapController.move(latLng, 15);
      await _reverseGeocode(latLng);
    } catch (_) {
      _showSnack('Could not get location.');
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    try {
      final res = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/reverse?lat=${point.latitude}&lon=${point.longitude}&format=json'),
        headers: {'Accept-Language': 'en'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() => _selectedAddress = data['display_name'] ?? '');
      }
    } catch (_) {}
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) { setState(() => _suggestions = []); return; }
    _debounce = Timer(const Duration(milliseconds: 500), () => _fetchSuggestions(query.trim()));
  }

  Future<void> _fetchSuggestions(String query) async {
    setState(() => _loadingSuggestions = true);
    try {
      final res = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5'),
        headers: {'Accept-Language': 'en'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _suggestions = data.map<Map<String, dynamic>>((e) => {
            'name': e['display_name'] as String,
            'lat': double.parse(e['lat'] as String),
            'lon': double.parse(e['lon'] as String),
          }).toList();
        });
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _loadingSuggestions = false);
  }

  void _selectSuggestion(Map<String, dynamic> s) {
    final latLng = LatLng(s['lat'] as double, s['lon'] as double);
    _searchCtrl.text = s['name'] as String;
    setState(() {
      _selectedPin = latLng;
      _selectedAddress = s['name'] as String;
      _suggestions = [];
    });
    _mapController.move(latLng, 15);
    FocusScope.of(context).unfocus();
  }

  void _onMapTap(TapPosition _, LatLng point) {
    setState(() { _selectedPin = point; _suggestions = []; });
    FocusScope.of(context).unfocus();
    _reverseGeocode(point);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Shoot Location'),
          // Map with search bar floating on top
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _defaultCenter,
                    initialZoom: 5,
                    onTap: _onMapTap,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.photographer_customer_app',
                    ),
                    if (_selectedPin != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _selectedPin!,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                          ),
                        ],
                      ),
                  ],
                ),
                // Search bar floating over map
                Positioned(
                  top: 16, left: 16, right: 16,
                  child: Column(
                    children: [
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: AppColors.textHint, size: 18),
                            const SizedBox(width: 4),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: _onSearchChanged,
                                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                                decoration: const InputDecoration(
                                  hintText: 'Search Location',
                                  hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_loadingSuggestions)
                              const SizedBox(
                                width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.buttonBlue),
                              )
                            else if (_searchCtrl.text.isNotEmpty)
                              GestureDetector(
                                onTap: () { _searchCtrl.clear(); setState(() => _suggestions = []); },
                                child: const Icon(Icons.close, color: AppColors.textHint, size: 18),
                              ),
                          ],
                        ),
                      ),
                      if (_suggestions.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _suggestions.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (_, i) => ListTile(
                              dense: true,
                              leading: const Icon(Icons.location_on_outlined, color: AppColors.buttonBlue, size: 18),
                              title: Text(
                                _suggestions[i]['name'] as String,
                                style: const TextStyle(fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _selectSuggestion(_suggestions[i]),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Current location button
                Positioned(
                  right: 16, bottom: 16,
                  child: GestureDetector(
                    onTap: _loadingLocation ? null : _getCurrentLocation,
                    child: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
                      ),
                      child: _loadingLocation
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.buttonBlue),
                            )
                          : const Icon(Icons.my_location_rounded, color: AppColors.buttonBlue, size: 22),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Selected address
          if (_selectedAddress.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.buttonBlue, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _selectedAddress,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          // Confirm button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: PrimaryButton(
              label: 'Confirm Location',
              onPressed: _selectedPin == null
                  ? null
                  : () => Navigator.pop(
                        context,
                        _selectedAddress.isNotEmpty ? _selectedAddress : 'Selected Location',
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

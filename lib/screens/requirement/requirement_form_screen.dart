import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/primary_button.dart';
import '../../services/api_service.dart';
import 'shoot_location_screen.dart';

class RequirementFormScreen extends StatefulWidget {
  final String category;
  final String categoryId;
  const RequirementFormScreen({
    super.key,
    required this.category,
    this.categoryId = 'all',
  });

  @override
  State<RequirementFormScreen> createState() => _RequirementFormScreenState();
}

class _RequirementFormScreenState extends State<RequirementFormScreen> {
  final _dateCtrl         = TextEditingController();
  final _timeCtrl         = TextEditingController();
  final _locationCtrl     = TextEditingController();
  final _flatCtrl         = TextEditingController();
  final _landmarkCtrl     = TextEditingController();
  final _subcategoryCtrl  = TextEditingController();

  List<Map<String, dynamic>> _services      = [];
  List<Map<String, dynamic>> _addons        = [];
  List<Map<String, dynamic>> _subcategories = [];

  final Set<String>                      _selectedServiceIds = {};
  final Map<String, TextEditingController> _hoursCtrl        = {};
  final Map<String, TextEditingController> _providersCtrl    = {};
  final Set<String>                      _selectedAddonIds   = {};
  String? _selectedSubcategoryId;

  bool _loading          = true;
  bool _shootExpanded    = true;
  bool _servicesExpanded = true;
  bool _addonsExpanded   = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        ApiService.fetchServices(),
        ApiService.fetchAddons(),
        widget.categoryId != 'all'
            ? ApiService.fetchSubcategories(widget.categoryId)
            : Future.value(<Map<String, dynamic>>[]),
      ]);
      if (mounted) {
        setState(() {
          _services      = results[0].where((s) => s['active'] != false).toList();
          _addons        = results[1].where((a) => a['active'] != false).toList();
          _subcategories = results[2].where((s) => s['active'] != false).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _locationCtrl.dispose();
    _flatCtrl.dispose();
    _landmarkCtrl.dispose();
    _subcategoryCtrl.dispose();
    for (final c in _hoursCtrl.values)     c.dispose();
    for (final c in _providersCtrl.values) c.dispose();
    super.dispose();
  }

  void _toggleService(String id, bool selected) {
    setState(() {
      if (selected) {
        _selectedServiceIds.add(id);
        _hoursCtrl.putIfAbsent(id, () => TextEditingController(text: '1'));
        _providersCtrl.putIfAbsent(id, () => TextEditingController(text: '1'));
      } else {
        _selectedServiceIds.remove(id);
        _hoursCtrl.remove(id)?.dispose();
        _providersCtrl.remove(id)?.dispose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          InnerPageHeader(title: widget.category),
          if (_loading)
            const Expanded(
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.buttonBlue)))
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    _buildSection(
                      title: 'Shoot Details',
                      expanded: _shootExpanded,
                      onToggle: () =>
                          setState(() => _shootExpanded = !_shootExpanded),
                      child: _buildShootDetailsFields(context),
                    ),
                    const SizedBox(height: 26),
                    _buildSection(
                      title: 'Services',
                      expanded: _servicesExpanded,
                      onToggle: () => setState(
                          () => _servicesExpanded = !_servicesExpanded),
                      child: _buildServicesSection(),
                    ),
                    const SizedBox(height: 26),
                    _buildSection(
                      title: 'Add-Ons',
                      expanded: _addonsExpanded,
                      onToggle: () =>
                          setState(() => _addonsExpanded = !_addonsExpanded),
                      child: _buildAddonsSection(),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          _FixedCta(
            child: PrimaryButton(
              label: 'Continue',
              onPressed: _loading ? null : () => _onContinue(context),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Services ────────────────────────────────────────────────────────────────
  Widget _buildServicesSection() {
    if (_services.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Text('No services available',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return Column(
      children: _services.asMap().entries
          .map((e) => _buildServiceItem(e.value, e.key))
          .toList(),
    );
  }

  Widget _buildServiceItem(Map<String, dynamic> svc, int index) {
    final id       = svc['id'] as String;
    final name     = svc['name'] as String;
    final selected = _selectedServiceIds.contains(id);

    return GestureDetector(
      onTap: () => _toggleService(id, !selected),
      child: Container(
        margin: EdgeInsets.only(bottom: index < _services.length - 1 ? 10 : 0),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.buttonBlue : Colors.white,
                      border: Border.all(color: AppColors.buttonBlue),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 11, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF2C2C2C)),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Hours',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF5A5A5A))),
                          const SizedBox(height: 4),
                          _ServiceTextField(controller: _hoursCtrl[id]!),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('No. of Providers',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF5A5A5A))),
                          const SizedBox(height: 4),
                          _ServiceTextField(controller: _providersCtrl[id]!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Add-Ons ─────────────────────────────────────────────────────────────────
  Widget _buildAddonsSection() {
    if (_addons.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Text('No add-ons available',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return Column(
      children: _addons.asMap().entries
          .map((e) => _buildAddonItem(e.value, e.key))
          .toList(),
    );
  }

  Widget _buildAddonItem(Map<String, dynamic> addon, int index) {
    final id       = addon['id'] as String;
    final name     = addon['name'] as String;
    final selected = _selectedAddonIds.contains(id);

    return GestureDetector(
      onTap: () => setState(() {
        if (selected) _selectedAddonIds.remove(id);
        else _selectedAddonIds.add(id);
      }),
      child: Container(
        margin: EdgeInsets.only(bottom: index < _addons.length - 1 ? 10 : 0),
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: selected ? AppColors.buttonBlue : Colors.white,
                border: Border.all(color: AppColors.buttonBlue),
                borderRadius: BorderRadius.circular(2),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 11, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF2C2C2C)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Section wrapper ─────────────────────────────────────────────────────────
  Widget _buildSection({
    required String title,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onToggle,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C2C2C))),
              Icon(
                expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
        if (expanded) ...[
          const SizedBox(height: 12),
          child,
        ],
      ],
    );
  }

  // ─── Shoot details ────────────────────────────────────────────────────────────
  Widget _buildShootDetailsFields(BuildContext context) {
    return Column(
      children: [
        if (_subcategories.isNotEmpty) ...[
          _buildSubcategoryDropdown(context),
          const SizedBox(height: 15),
        ],
        Row(
          children: [
            Expanded(
                child: _OutlinedField(
              controller: _dateCtrl,
              hint: 'Date',
              suffix: Icons.calendar_month_rounded,
              onTap: () async {
                final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030));
                if (d != null) {
                  _dateCtrl.text =
                      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                }
              },
            )),
            const SizedBox(width: 10),
            Expanded(
                child: _OutlinedField(
              controller: _timeCtrl,
              hint: 'Time',
              suffix: Icons.access_time_rounded,
              onTap: () async {
                final t = await showTimePicker(
                    context: context, initialTime: TimeOfDay.now());
                if (t != null && context.mounted) {
                  _timeCtrl.text = t.format(context);
                }
              },
            )),
          ],
        ),
        const SizedBox(height: 15),
        _OutlinedField(
          controller: _locationCtrl,
          hint: 'Shoot Location',
          suffix: Icons.location_on_outlined,
          onTap: () async {
            final result = await Navigator.push<String>(context,
                MaterialPageRoute(builder: (_) => const ShootLocationScreen()));
            if (result != null && result.isNotEmpty) {
              _locationCtrl.text = result;
            }
          },
        ),
        const SizedBox(height: 15),
        _OutlinedField(
          controller: _flatCtrl,
          hint: 'Flat No / Flat Name / Society Name',
          label: 'Flat No / Flat Name / Society Name',
        ),
        const SizedBox(height: 15),
        _OutlinedField(
          controller: _landmarkCtrl,
          hint: 'E.g. Landmark',
          label: 'Landmark (Optional)',
        ),
      ],
    );
  }

  Widget _buildSubcategoryDropdown(BuildContext context) {
    return _OutlinedField(
      controller: _subcategoryCtrl,
      hint: 'Select Sub Category',
      label: 'Sub Category',
      suffix: Icons.keyboard_arrow_down_rounded,
      onTap: () => _showSubcategorySheet(context),
    );
  }

  void _showSubcategorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'Sub Category',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C2C2C)),
              ),
            ),
            ..._subcategories.map((s) {
              final id       = s['id'] as String;
              final name     = s['name'] as String;
              final selected = _selectedSubcategoryId == id;
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedSubcategoryId = id;
                    _subcategoryCtrl.text = name;
                  });
                  Navigator.pop(ctx);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 14,
                            color: selected
                                ? AppColors.buttonBlue
                                : const Color(0xFF2C2C2C),
                            fontWeight: selected
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check,
                            size: 18, color: AppColors.buttonBlue),
                    ],
                  ),
                ),
              );
            }),
            SizedBox(
                height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  // ─── Continue ─────────────────────────────────────────────────────────────────
  void _onContinue(BuildContext context) {
    if (_selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one service')));
      return;
    }

    final selectedSvcs   = _services.where((s) => _selectedServiceIds.contains(s['id'])).toList();
    final selectedAddonsData = _addons.where((a) => _selectedAddonIds.contains(a['id'])).toList();

    // Build selectedServices with hours and numProviders
    final selectedSvcsData = selectedSvcs.map((s) {
      final id = s['id'] as String;
      return {
        'id': id,
        'name': s['name'],
        'hours': int.tryParse(_hoursCtrl[id]?.text.trim() ?? '1') ?? 1,
        'numProviders': int.tryParse(_providersCtrl[id]?.text.trim() ?? '1') ?? 1,
      };
    }).toList();

    // Build selectedAddons
    final selectedAddonsMapped = selectedAddonsData.map((a) {
      return {'id': a['id'], 'name': a['name']};
    }).toList();

    final reqs = [
      ...selectedSvcs.map((s) {
        final id        = s['id'] as String;
        final hours     = _hoursCtrl[id]?.text.trim() ?? '';
        final providers = _providersCtrl[id]?.text.trim() ?? '';
        final parts = [
          if (hours.isNotEmpty) '$hours hr${hours == '1' ? '' : 's'}',
          if (providers.isNotEmpty)
            '$providers provider${providers == '1' ? '' : 's'}',
        ];
        return parts.isEmpty
            ? s['name'] as String
            : '${s['name']} (${parts.join(', ')})';
      }),
      ...selectedAddonsData.map((a) => a['name'] as String),
    ];

    final address = [
      _locationCtrl.text.trim(),
      _flatCtrl.text.trim(),
      _landmarkCtrl.text.trim(),
    ].where((s) => s.isNotEmpty).join(', ');

    final now = DateTime.now();
    final booking = BookingModel(
      id: 'BK${now.millisecondsSinceEpoch}',
      status: BookingStatus.requested,
      category: widget.category,
      shootDate: _dateCtrl.text.isEmpty ? 'TBD' : _dateCtrl.text,
      shootTime: _timeCtrl.text.isEmpty ? 'TBD' : _timeCtrl.text,
      shootAddress: address.isEmpty ? 'Address not specified' : address,
      bookedOn:
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
      requirements: reqs,
      requirementCost: 0,
      selectedServices: selectedSvcsData,
      selectedAddons: selectedAddonsMapped,
    );

    Navigator.pushNamed(context, AppRoutes.orderSummary, arguments: booking);
  }
}

// ─── Service input field (hours / providers) ──────────────────────────────────

class _ServiceTextField extends StatelessWidget {
  final TextEditingController controller;
  const _ServiceTextField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(fontSize: 14, color: Color(0xFF2C2C2C)),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE7E7E7))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE7E7E7))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.buttonBlue, width: 1.5)),
      ),
    );
  }
}

// ─── Shared outlined field ────────────────────────────────────────────────────

class _OutlinedField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? label;
  final IconData? suffix;
  final VoidCallback? onTap;

  const _OutlinedField(
      {required this.controller,
      required this.hint,
      this.label,
      this.suffix,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: onTap != null,
      onTap: onTap,
      style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label ?? hint,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(
            color: AppColors.floatingLabel,
            fontSize: 14,
            fontWeight: FontWeight.w500),
        floatingLabelStyle: const TextStyle(
            color: AppColors.floatingLabel,
            fontSize: 14,
            fontWeight: FontWeight.w500),
        hintStyle:
            const TextStyle(color: AppColors.inputHint, fontSize: 13),
        suffixIcon: suffix != null
            ? Icon(suffix, size: 18, color: AppColors.textHint)
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.inputBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.inputBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.buttonBlue, width: 1.5)),
      ),
    );
  }
}

// ─── Fixed CTA bar ────────────────────────────────────────────────────────────

class _FixedCta extends StatelessWidget {
  final Widget child;
  const _FixedCta({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              offset: const Offset(0, -4),
              blurRadius: 12)
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      child: child,
    );
  }
}

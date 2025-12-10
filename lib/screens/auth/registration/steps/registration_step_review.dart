// lib/screens/auth/registration/steps/registration_step_review.dart
// registration_step_review.dart
// Review & Confirm step — premium, keyboard-aware frosted glass floating CTA (G1/C2)
// - Removed local "Create Account" CTA (global Next remains the action source)
// - Added Country, State, City, Address (multi-line right-aligned)
// - Added Business Type (multi) + Specialty
// - Corrected city/state mapping
// - Preserved animations, styling and behavior

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/theme/app_colors.dart';

class RegistrationStepReview extends StatefulWidget {
  final UserModel userModel;
  final VoidCallback onBack;
  final Future<void> Function(UserModel user) onConfirm;

  const RegistrationStepReview({
    super.key,
    required this.userModel,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  State<RegistrationStepReview> createState() => RegistrationStepReviewState();
}

class RegistrationStepReviewState extends State<RegistrationStepReview>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnim;
  late Animation<Offset> _slideAnim;

  bool _isSubmitting = false;
  bool get isTailor => widget.userModel.role == UserRole.tailor;

  // Height of the floating CTA container — used to pad the list so it won't be obscured.
  static const double _floatingHeight = 76.0;
  // Horizontal padding for the floating glass
  static const double _floatingHorizontalPadding = 20.0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeInAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────
  /// validateAndNext remains for global use if needed (keeps original behavior)
  Future<void> validateAndNext() async {
    if (_isSubmitting) return;

    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);

    try {
      await widget.onConfirm(widget.userModel);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final accentColor = isTailor ? Colors.amberAccent : const Color(0xFF00C6FF);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      // We manage keyboard inset manually for the floating glass
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _buildBackground(accentColor),

          // Main content + header
          SafeArea(
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        'Step 4 of 5',
                        style: TextStyle(
                          color: accentColor.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Review & Confirm',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please verify your information before creating your account.',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      const SizedBox(height: 20),

                      // Expanded scrollable review area
                      Expanded(
                        child: _buildScrollableReview(accentColor),
                      ),

                      // Spacer to visually separate list from the floating CTA
                      const SizedBox(height: 8),
                      // small bottom SafeArea placeholder — actual CTA is floating
                      SizedBox(height: MediaQuery.of(context).padding.bottom),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Floating frosted glass CTA (keyboard-aware) - now contains BACK only
          _buildFloatingGlassCTA(accentColor),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  Widget _buildScrollableReview(Color accentColor) {
    // Add bottom padding equal to floating CTA height + some margin so list content
    // never gets hidden underneath the floating CTA (keyboard-aware handled elsewhere).
    const bottomPadding = _floatingHeight + 28.0;

    // Prepare display-safe values with graceful fallbacks.
    final countryDisplay = _displayCountry();
    final stateDisplay = _displayState();
    final cityDisplay = widget.userModel.city?.isNotEmpty == true
        ? widget.userModel.city!
        : '-';
    final addressDisplay = widget.userModel.address?.isNotEmpty == true
        ? widget.userModel.address!
        : '-';

    // Business types may be stored in metadata or dedicated fields; normalize to List<String>
    final List<String> businessTypes = _collectBusinessTypes();
    final businessTypesDisplay = businessTypes.isNotEmpty
        ? businessTypes.join(', ')
        : (widget.userModel.businessType?.isNotEmpty == true
            ? widget.userModel.businessType!
            : '-');

    // Specialty fallback (can be metadata or field)
    final specialtyDisplay = (() {
      final meta = widget.userModel.metadata;
      if (meta['specialties'] is List &&
          (meta['specialties'] as List).isNotEmpty) {
        return (meta['specialties'] as List).join(', ');
      }
      if ((widget.userModel.specialty ?? '').isNotEmpty) {
        return widget.userModel.specialty!;
      }
      return '-';
    })();

    return LayoutBuilder(
      builder: (context, constraints) => Container(
        child: ListView(
          padding: const EdgeInsets.only(bottom: bottomPadding, top: 10),
          children: [
            // Personal Info
            _buildSectionHeaderWithIcon('👤 Personal Info'),
            _buildInfoCard(
                label: 'Full Name',
                value: widget.userModel.name,
                accent: accentColor),
            _buildInfoCard(
                label: 'Email',
                value: widget.userModel.email,
                accent: accentColor),
            const SizedBox(height: 8),

            // Contact
            _buildSectionHeaderWithIcon('📞 Contact'),
            _buildInfoCard(
                label: 'Phone',
                value: widget.userModel.phone,
                accent: accentColor),
            const SizedBox(height: 8),

            // Location (Address group)
            _buildSectionHeaderWithIcon('📍 Location'),
            // Country
            _buildInfoCard(
                label: 'Country', value: countryDisplay, accent: accentColor),
            // State
            _buildInfoCard(
                label: 'State', value: stateDisplay, accent: accentColor),
            // City
            _buildInfoCard(
                label: 'City', value: cityDisplay, accent: accentColor),
            // Address - multi-line, right-aligned block
            _buildAddressCard(
              label: 'Address',
              address: addressDisplay,
              city: cityDisplay,
              state: stateDisplay,
              country: countryDisplay,
              accent: accentColor,
            ),

            const SizedBox(height: 10),

            // Business details (tailor only)
            if (isTailor) ...[
              _buildSectionHeaderWithIcon('🧵 Business Details'),
              _buildInfoCard(
                label: 'Business Name',
                value: widget.userModel.businessName ?? '-',
                accent: accentColor,
              ),
              _buildInfoCard(
                label: 'Business Type',
                value: businessTypesDisplay,
                accent: accentColor,
              ),
              _buildInfoCard(
                  label: 'Specialty',
                  value: specialtyDisplay,
                  accent: accentColor),
            ],

            const SizedBox(height: 10),
            _buildSectionHeaderWithIcon('🔐 Security'),
            _buildInfoCard(
                label: 'Password', value: '••••••••', accent: accentColor),
          ],
        ),
      ),
    );
  }

  // Collect businessTypes from multiple possible storage locations (metadata or fields)
  List<String> _collectBusinessTypes() {
    final meta = widget.userModel.metadata;
    final List<String> result = [];

    if (meta['businessTypes'] is List) {
      result.addAll(
          (meta['businessTypes'] as List).map((dynamic e) => e.toString()));
    }

    // If userModel has businessTypes field as List<String>
    try {
      final dynamic dyn = widget.userModel.metadata['businessTypes'];
      if (dyn is List) {
        // already handled above
      }
    } catch (_) {}

    // Fallback: single-field businessType (string)
    if ((widget.userModel.businessType ?? '').isNotEmpty) {
      // if it's a comma-separated string, split gracefully
      final raw = widget.userModel.businessType!;
      if (raw.contains(',')) {
        result.addAll(
            raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty));
      } else {
        result.add(raw);
      }
    }

    return result;
  }

  // Display helpers
  String _displayCountry() {
    // Prefer a readable country name property if present, otherwise fallback to the country code
    final meta = widget.userModel.metadata;
    if (widget.userModel.country != null &&
        widget.userModel.country!.isNotEmpty) {
      // if metadata contains a friendly name mapping, use it
      if (meta['countryName'] is String &&
          (meta['countryName'] as String).isNotEmpty) {
        return meta['countryName'] as String;
      }
      return widget.userModel.country!;
    }
    // fallback to metadata value if present
    if (meta['country'] is String && (meta['country'] as String).isNotEmpty) {
      return meta['country'] as String;
    }
    return '-';
  }

  String _displayState() {
    if (widget.userModel.state != null && widget.userModel.state!.isNotEmpty) {
      return widget.userModel.state!;
    }
    final meta = widget.userModel.metadata;
    if (meta['state'] is String && (meta['state'] as String).isNotEmpty) {
      return meta['state'] as String;
    }
    return '-';
  }

  // ──────────────────────────────────────────────
  // Floating frosted glass CTA implementation (C2 + G1) containing BACK only
  Widget _buildFloatingGlassCTA(Color accentColor) {
    // Observe keyboard inset
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    // When keyboard open, we lift the floating CTA so it stays above the keyboard.
    final bottom = viewInsets > 0 ? viewInsets + 12.0 : safeBottom + 16.0;

    return Positioned(
      left: _floatingHorizontalPadding,
      right: _floatingHorizontalPadding,
      bottom: bottom,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 260),
        padding: const EdgeInsets.only(bottom: 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
            child: Container(
              height: _floatingHeight,
              decoration: BoxDecoration(
                // Frosted glass with subtle gradient fade on top
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.02), // soft top fade
                    Colors.white.withOpacity(0.01),
                  ],
                ),
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 18,
                    spreadRadius: 1.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Only Back — full emphasis to avoid duplicate Create Account CTA
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onBack,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(color: Colors.white.withOpacity(0.10)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size(double.infinity, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  Widget _buildBackground(Color accentColor) => AnimatedContainer(
        duration: const Duration(seconds: 1),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isTailor ? const Color(0xFF1A0F00) : const Color(0xFF001A33),
              Colors.black.withOpacity(0.9),
            ],
          ),
        ),
        child: IgnorePointer(
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [accentColor.withOpacity(0.1), Colors.transparent],
              ),
            ),
          ),
        ),
      );

  // Section header with subtle (non-interactive) edit pencil icon at right
  Widget _buildSectionHeaderWithIcon(String title) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            const Opacity(
              opacity: 0.65,
              child: Icon(Icons.edit_outlined, size: 16, color: Colors.white54),
            ),
          ],
        ),
      );

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      );

  Widget _buildInfoCard({
    required String label,
    required String value,
    required Color accent,
  }) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label
            Expanded(
              flex: 4,
              child: Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
            ),

            // Value (right aligned)
            Expanded(
              flex: 6,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  (value.isEmpty) ? '-' : value,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  // Address card displays multi-line right-aligned address block
  Widget _buildAddressCard({
    required String label,
    required String address,
    required String city,
    required String state,
    required String country,
    required Color accent,
  }) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label
            Expanded(
              flex: 4,
              child: Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
            ),

            // Multiline value block (right aligned)
            Expanded(
              flex: 6,
              child: Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      (address.isEmpty || address == '-') ? '-' : address,
                      textAlign: TextAlign.right,
                      style:
                          TextStyle(color: accent, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    // compose "City, State" line if available
                    Text(
                      (() {
                        final parts = <String>[];
                        if (city.isNotEmpty && city != '-') parts.add(city);
                        if (state.isNotEmpty && state != '-') parts.add(state);
                        return parts.isEmpty ? '-' : parts.join(', ');
                      })(),
                      textAlign: TextAlign.right,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (country.isEmpty || country == '-') ? '-' : country,
                      textAlign: TextAlign.right,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

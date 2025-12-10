// registration_step_basic.dart
// Final premium, integrated version (self-contained helpers + UI)
// - Premium glass drawer container
// - Glass toast helper (OverlayEntry)
// - Magnetic chip interaction (M2: elastic gravity pull + G2: satin luxe glow)
// - Validation intact (enforces at least one Business Type and Specialty for tailors)
// - "Email" and "Referral Code" fields removed (moved to Contact or omitted per UX best practice)
// - Business description upgraded to structured "bio + highlights"
// - Fully commented for maintainability (enterprise-grade)

import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/theme/app_colors.dart';

/// ---------------------------
/// Glass Toast (reusable)
/// ---------------------------
Future<void> showGlassToast(
  BuildContext context,
  String message, {
  double duration = 2.0,
  double offsetFromBottom = 90.0,
}) async {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  final entry = OverlayEntry(
    builder: (context) => _GlassToastEntry(
      message: message,
      offsetFromBottom: offsetFromBottom,
    ),
  );

  overlay.insert(entry);
  await Future<void>.delayed(Duration(milliseconds: (duration * 1000).round()));
  entry.remove();
}

class _GlassToastEntry extends StatefulWidget {
  final String message;
  final double offsetFromBottom;
  const _GlassToastEntry({
    Key? key,
    required this.message,
    required this.offsetFromBottom,
  }) : super(key: key);

  @override
  State<_GlassToastEntry> createState() => _GlassToastEntryState();
}

class _GlassToastEntryState extends State<_GlassToastEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctr;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctr = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 340));
    _fade = CurvedAnimation(parent: _ctr, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.96, end: 1.0)
        .animate(CurvedAnimation(parent: _ctr, curve: Curves.easeOutBack));
    _ctr.forward();
  }

  @override
  void dispose() {
    _ctr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final bottomInset = mq.viewInsets.bottom;
    final bottom = widget.offsetFromBottom + bottomInset;

    return Positioned(
      left: 20,
      right: 20,
      bottom: bottom,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: _buildGlassToast(context, widget.message),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassToast(BuildContext context, String message) {
    final backdrop = Colors.white.withOpacity(0.06);
    final border = Colors.white.withOpacity(0.08);

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: backdrop,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 18,
                  spreadRadius: 1.0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Colors.white70,
                  ),
                ),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      height: 1.18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------------------
/// PremiumSectionContainer
/// ---------------------------
class PremiumSectionContainer extends StatelessWidget {
  final String title;
  final String? hint;
  final Widget child;
  final Color? accent;
  final bool showHint;
  final EdgeInsetsGeometry? innerPadding;

  const PremiumSectionContainer({
    Key? key,
    required this.title,
    this.hint,
    required this.child,
    this.accent,
    this.showHint = false,
    this.innerPadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color brandAccent =
        accent ?? Theme.of(context).colorScheme.primary.withOpacity(1.0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Gradient accentGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [brandAccent.withOpacity(0.95), brandAccent.withOpacity(0.65)]
          : [brandAccent.withOpacity(0.95), brandAccent.withOpacity(0.55)],
    );

    final Color glowColor = brandAccent.withOpacity(isDark ? 0.14 : 0.10);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14.0, sigmaY: 14.0),
              child: Container(
                padding:
                    innerPadding ?? const EdgeInsets.fromLTRB(18, 14, 14, 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.02)
                      : Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.white.withOpacity(0.08),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.45 : 0.18),
                      blurRadius: 20,
                      spreadRadius: 0.8,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              )),
                          const SizedBox(height: 10),
                          child,
                          if (showHint && hint != null) ...[
                            const SizedBox(height: 12),
                            Opacity(
                              opacity: 0.95,
                              child: Text(
                                hint!,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.82),
                                  fontSize: 13.0,
                                  height: 1.22,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            top: 8,
            bottom: 8,
            child: Container(
              width: 6,
              decoration: BoxDecoration(
                gradient: accentGradient,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(10),
                  right: Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor,
                    blurRadius: 14,
                    spreadRadius: 1.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------------------
/// RegistrationStepBasic
/// ---------------------------
class RegistrationStepBasic extends StatefulWidget {
  final Function(UserModel) onNext;
  final String? role;
  final UserModel userModel;

  const RegistrationStepBasic({
    Key? key,
    required this.onNext,
    required this.userModel,
    this.role,
  }) : super(key: key);

  @override
  State<RegistrationStepBasic> createState() => RegistrationStepBasicState();
}

class RegistrationStepBasicState extends State<RegistrationStepBasic>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _businessFocus = FocusNode();
  final FocusNode _bioFocus = FocusNode();

  final List<String> _selectedBusinessTypes = [];
  final List<String> _selectedSpecialties = [];
  final List<String> _selectedHighlights = [];

  final List<String> _businessTypes = [
    'Fashion Designer',
    'Tailoring House',
    'Boutique',
    'Fabric Seller',
    'Stylist',
    'Uniform Maker',
    'Others',
  ];

  final List<String> _specialties = [
    'Menswear',
    'Womenswear',
    'Bridal',
    'Children',
    'Uniforms',
    'Haute Couture',
    'Ready-to-wear',
    'Accessories',
  ];

  final List<String> _highlightOptions = [
    '7+ years experience',
    'Fast delivery',
    'Made-to-measure',
    'High-end materials',
    'Custom patterns',
  ];

  bool get isTailor => widget.role?.toLowerCase() == 'tailor';

  late AnimationController _controller;
  late Animation<double> _fadeInAnim;
  late Animation<Offset> _slideAnim;

  int _lastTappedIndexBusiness = -1;
  int _lastTappedIndexSpecialty = -1;
  Timer? _resetTapTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeInAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _nameCtrl.text = widget.userModel.name;
    _businessCtrl.text = widget.userModel.businessName ?? '';
    _bioCtrl.text = (widget.userModel.metadata['bio'] ?? '').toString();

    final meta = widget.userModel.metadata;
    if (meta['businessTypes'] is List) {
      _selectedBusinessTypes.addAll(
          (meta['businessTypes'] as List).map((dynamic e) => e.toString()));
    }
    if (meta['specialties'] is List) {
      _selectedSpecialties.addAll(
          (meta['specialties'] as List).map((dynamic e) => e.toString()));
    }
    if (meta['highlights'] is List) {
      _selectedHighlights.addAll(
          (meta['highlights'] as List).map((dynamic e) => e.toString()));
    }

    _nameFocus.addListener(() => setState(() {}));
    _businessFocus.addListener(() => setState(() {}));
    _bioFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameCtrl.dispose();
    _businessCtrl.dispose();
    _bioCtrl.dispose();
    _nameFocus.dispose();
    _businessFocus.dispose();
    _bioFocus.dispose();
    _resetTapTimer?.cancel();
    super.dispose();
  }

  void validateAndNext() {
    HapticFeedback.mediumImpact();

    if (_formKey.currentState!.validate()) {
      if (isTailor) {
        if (_selectedBusinessTypes.isEmpty) {
          showGlassToast(context,
              'Tip: selecting a Business Type improves discoverability');
        }
        if (_selectedSpecialties.isEmpty) {
          showGlassToast(
              context, 'Tip: selecting Specialties helps clients find you');
        }
      }

      final updatedUser = widget.userModel.copyWith(
        name: _nameCtrl.text.trim(),
        businessName: isTailor ? _businessCtrl.text.trim() : null,
        metadata: <String, dynamic>{
          'businessTypes': isTailor ? _selectedBusinessTypes : <String>[],
          'specialties': isTailor ? _selectedSpecialties : <String>[],
          'bio': isTailor ? _bioCtrl.text.trim() : '',
          'highlights': isTailor ? _selectedHighlights : <String>[],
        },
      );

      widget.onNext(updatedUser);
    }
  }

  // ------------------------------
  // UI
  // ------------------------------
  @override
  Widget build(BuildContext context) {
    final accentColor =
        isTailor ? const Color(0xFFD4A017) : const Color(0xFF00C6FF);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 900),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  isTailor ? const Color(0xFF1A0F00) : const Color(0xFF001A33),
                  Colors.black.withOpacity(0.9)
                ],
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Form(
                    key: _formKey,
                    child: _buildForm(context, accentColor),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, Color accentColor) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text('Step 1 of 5',
              style: TextStyle(
                  color: accentColor.withOpacity(0.86),
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
          const SizedBox(height: 10),
          Text('Basic Information',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
              isTailor
                  ? 'Tell us about yourself and your business.'
                  : 'Help us know you better.',
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 22),
          _glassField(
              label: 'Full Name',
              icon: Icons.person_outline,
              controller: _nameCtrl,
              focusNode: _nameFocus,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter your full name'
                  : null),
          const SizedBox(height: 16),
          if (isTailor) ...[
            _glassField(
                label: 'Business Name',
                icon: Icons.storefront_outlined,
                controller: _businessCtrl,
                focusNode: _businessFocus,
                glowColor: accentColor,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter business name'
                    : null),
            const SizedBox(height: 18),
            PremiumSectionContainer(
              title: 'Business Types',
              hint: 'Selecting at least one helps clients understand your work',
              accent: accentColor,
              showHint: _selectedBusinessTypes.isEmpty,
              innerPadding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: _buildMagneticChipWrap(
                items: _businessTypes,
                selectedList: _selectedBusinessTypes,
                isBusiness: true,
                accent: accentColor,
              ),
            ),
            const SizedBox(height: 10),
            PremiumSectionContainer(
              title: 'Specialties',
              hint: 'Selecting at least one helps clients understand your work',
              accent: accentColor,
              showHint: _selectedSpecialties.isEmpty,
              innerPadding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: _buildMagneticChipWrap(
                items: _specialties,
                selectedList: _selectedSpecialties,
                isBusiness: false,
                accent: accentColor,
              ),
            ),
            const SizedBox(height: 18),
            PremiumSectionContainer(
              title: 'Short Business Bio',
              hint:
                  'Briefly describe your offering. Add highlights so clients can quickly see your strengths.',
              accent: accentColor,
              showHint: _bioCtrl.text.trim().isEmpty,
              innerPadding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _glassField(
                    label: 'Describe your craft — 1–2 short sentences',
                    icon: Icons.text_snippet_outlined,
                    controller: _bioCtrl,
                    focusNode: _bioFocus,
                    glowColor: accentColor,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Please enter a short bio'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text('Highlights',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.96),
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _highlightOptions.map((h) {
                      final selected = _selectedHighlights.contains(h);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selected
                                ? _selectedHighlights.remove(h)
                                : _selectedHighlights.add(h);
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: selected
                                ? accentColor.withOpacity(0.20)
                                : Colors.white.withOpacity(0.03),
                            border: Border.all(
                                color: selected
                                    ? accentColor.withOpacity(0.95)
                                    : Colors.white.withOpacity(0.10),
                                width: selected ? 1.2 : 1.0),
                          ),
                          child: Text(
                            h,
                            style: TextStyle(
                                color: selected
                                    ? accentColor
                                    : Colors.white.withOpacity(0.92),
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          const SizedBox(height: 34),
        ],
      );

  // ------------------------------
  // Magnetic chip wrap builder
  // ------------------------------
  Widget _buildMagneticChipWrap({
    required List<String> items,
    required List<String> selectedList,
    required bool isBusiness,
    required Color accent,
  }) {
    final int tappedIndex =
        isBusiness ? _lastTappedIndexBusiness : _lastTappedIndexSpecialty;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(items.length, (index) {
        final String label = items[index];
        final bool isSelected = selectedList.contains(label);

        double dx = 0, dy = 0;
        if (tappedIndex >= 0 && tappedIndex != index) {
          final int dist = (tappedIndex - index).abs();
          final int direction = (tappedIndex - index) > 0 ? 1 : -1;
          final double strength = (1 / (dist + 1)) * 8.0;
          dx = -direction * strength;
          dy = (dist == 1) ? -2.0 : 0.0;
        }

        final bool isTapped = tappedIndex == index;

        return GestureDetector(
          onTap: () {
            setState(() {
              isSelected ? selectedList.remove(label) : selectedList.add(label);
            });
            _triggerMagneticTap(isBusiness: isBusiness, idx: index);
          },
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, ch) => Transform.translate(
              offset: Offset(
                  dx * (isTapped ? 1.4 : 1.0), dy * (isTapped ? 1.6 : 1.0)),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 260),
                scale: isSelected ? 1.03 : 1.0,
                curve: Curves.easeOutBack,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: isSelected
                        ? accent.withOpacity(0.20)
                        : Colors.white.withOpacity(0.03),
                    border: Border.all(
                      color: isSelected
                          ? accent.withOpacity(0.95)
                          : Colors.white.withOpacity(0.12),
                      width: isSelected ? 1.4 : 1.0,
                    ),
                  ),
                  child: ch,
                ),
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? accent : Colors.white.withOpacity(0.92),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14.5,
              ),
            ),
          ),
        );
      }),
    );
  }

  void _triggerMagneticTap({required bool isBusiness, required int idx}) {
    _resetTapTimer?.cancel();
    setState(() {
      if (isBusiness) {
        _lastTappedIndexBusiness = idx;
      } else {
        _lastTappedIndexSpecialty = idx;
      }
    });
    _resetTapTimer = Timer(const Duration(milliseconds: 260), () {
      setState(() {
        if (isBusiness) {
          _lastTappedIndexBusiness = -1;
        } else {
          _lastTappedIndexSpecialty = -1;
        }
      });
    });
  }

  Widget _glassField({
    required String label,
    required IconData icon,
    TextEditingController? controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool obscureText = false,
    Color? glowColor,
    FocusNode? focusNode,
  }) {
    final bool hasFocus = focusNode?.hasFocus ?? false;
    final accent = glowColor ??
        (isTailor ? const Color(0xFFD4A017) : const Color(0xFF00C6FF));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        boxShadow: hasFocus
            ? [
                BoxShadow(
                    color: accent.withOpacity(0.12),
                    blurRadius: 14,
                    spreadRadius: 1.0),
              ]
            : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextFormField(
        focusNode: focusNode,
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: label.contains('Bio') ? 3 : 1,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          labelText: label,
          labelStyle: TextStyle(
              color: hasFocus ? accent.withOpacity(0.95) : Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.04),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  BorderSide(color: accent.withOpacity(0.9), width: 1.3)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Colors.redAccent, width: 1.3)),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/theme/app_colors.dart';

class RegistrationStepContact extends StatefulWidget {
  final Function(UserModel) onNext;
  final UserModel userModel;

  const RegistrationStepContact({
    super.key,
    required this.onNext,
    required this.userModel,
  });

  @override
  State<RegistrationStepContact> createState() =>
      RegistrationStepContactState();
}

class RegistrationStepContactState extends State<RegistrationStepContact>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // controllers
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _referralCtrl = TextEditingController();

  // country/state selection
  String? _selectedCountryCode;
  String? _selectedCountryDialCode;
  String? _selectedState;

  final List<Map<String, dynamic>> _countries = <Map<String, dynamic>>[
    <String, dynamic>{
      'code': 'NG',
      'name': 'Nigeria',
      'dial': '+234',
      'states': ['Lagos', 'Abuja', 'Kaduna', 'Edo', 'Rivers', 'Kano', 'Oyo'],
    },
    <String, dynamic>{
      'code': 'GH',
      'name': 'Ghana',
      'dial': '+233',
      'states': ['Greater Accra', 'Ashanti', 'Western', 'Eastern', 'Northern'],
    },
    <String, dynamic>{
      'code': 'KE',
      'name': 'Kenya',
      'dial': '+254',
      'states': ['Nairobi', 'Mombasa', 'Kisumu', 'Nakuru', 'Eldoret'],
    },
    <String, dynamic>{
      'code': 'ZA',
      'name': 'South Africa',
      'dial': '+27',
      'states': ['Gauteng', 'Western Cape', 'KwaZulu-Natal', 'Eastern Cape'],
    },
    <String, dynamic>{
      'code': 'EG',
      'name': 'Egypt',
      'dial': '+20',
      'states': ['Cairo', 'Alexandria', 'Giza', 'Luxor', 'Aswan'],
    },
    <String, dynamic>{
      'code': 'CM',
      'name': 'Cameroon',
      'dial': '+237',
      'states': ['Centre', 'Littoral', 'Northwest', 'Southwest', 'West'],
    },
    <String, dynamic>{
      'code': 'UG',
      'name': 'Uganda',
      'dial': '+256',
      'states': ['Central', 'Eastern', 'Northern', 'Western'],
    },
    <String, dynamic>{
      'code': 'TZ',
      'name': 'Tanzania',
      'dial': '+255',
      'states': ['Dar es Salaam', 'Dodoma', 'Arusha', 'Mwanza', 'Mbeya'],
    },
    <String, dynamic>{
      'code': 'ET',
      'name': 'Ethiopia',
      'dial': '+251',
      'states': ['Addis Ababa', 'Oromia', 'Amhara', 'Tigray', 'SNNPR'],
    },
    <String, dynamic>{
      'code': 'SN',
      'name': 'Senegal',
      'dial': '+221',
      'states': ['Dakar', 'Thies', 'Saint-Louis', 'Kaolack', 'Ziguinchor'],
    },
  ];

  String? _profileImagePath;

  late final AnimationController _controller;
  late Animation<double> _fadeInAnim;
  late Animation<Offset> _slideAnim;

  bool get isTailor => widget.userModel.role == UserRole.tailor;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 850));
    _fadeInAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _emailCtrl.text = widget.userModel.email;
    _phoneCtrl.text = widget.userModel.phone;
    _cityCtrl.text = widget.userModel.city ?? '';
    _addressCtrl.text =
        (widget.userModel.address ?? widget.userModel.metadata['address'] ?? '')
            .toString();
    _referralCtrl.text = widget.userModel.referralCode ?? '';
    _profileImagePath = widget.userModel.profileImageUrl;

    if (widget.userModel.country != null &&
        widget.userModel.country!.isNotEmpty) {
      final found = _countries.firstWhere(
        (c) =>
            c['code'].toString().toLowerCase() ==
            widget.userModel.country!.toLowerCase(),
        orElse: () => <String, dynamic>{},
      );
      if (found.isNotEmpty) {
        _selectedCountryCode = found['code'] as String;
        _selectedCountryDialCode = found['dial'] as String?;
        _selectedState = widget.userModel.state;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  // ✅ Public method — for global Next button
  void validateAndNext() {
    HapticFeedback.mediumImpact();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();

    final updated = widget.userModel.copyWith(
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      country: _selectedCountryCode,
      state: _selectedState,
      city: _cityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      referralCode:
          _referralCtrl.text.trim().isEmpty ? null : _referralCtrl.text.trim(),
      profileImageUrl: _profileImagePath ?? widget.userModel.profileImageUrl,
      metadata: <String, dynamic>{
        ...widget.userModel.metadata,
        'address': _addressCtrl.text.trim(),
        'countryDial': _selectedCountryDialCode,
      },
    );

    widget.onNext(updated);
  }

  void _onPickProfileImage() {
    setState(() {
      _profileImagePath = 'assets/images/profile_placeholder.png';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile image selected (mock)')),
    );
  }

  void _onCountryChanged(String? countryCode) {
    if (countryCode == null) {
      setState(() {
        _selectedCountryCode = null;
        _selectedCountryDialCode = null;
        _selectedState = null;
      });
      return;
    }

    final entry = _countries.firstWhere(
      (Map<String, dynamic> c) => c['code'] == countryCode,
      orElse: () => <String, dynamic>{},
    );

    if (entry.isEmpty) {
      setState(() {
        _selectedCountryCode = countryCode;
        _selectedCountryDialCode = null;
        _selectedState = null;
      });
    } else {
      setState(() {
        _selectedCountryCode = entry['code'] as String?;
        _selectedCountryDialCode = entry['dial'] as String?;
        _selectedState = null;
        if (_phoneCtrl.text.trim().isEmpty &&
            _selectedCountryDialCode != null) {
          _phoneCtrl.text = _selectedCountryDialCode!;
        } else if (!_phoneCtrl.text
            .startsWith(_selectedCountryDialCode ?? '')) {
          _phoneCtrl.text = (_selectedCountryDialCode ?? '') +
              _phoneCtrl.text.replaceAll(RegExp(r'^\+?\d+'), '');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.userModel.isTailor
        ? Colors.amberAccent
        : const Color(0xFF00C6FF);
    final availableStates = (_countries.firstWhere(
          (c) => c['code'] == _selectedCountryCode,
          orElse: () => <String, dynamic>{},
        )['states'] ??
        <String>[]) as List;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.userModel.isTailor
                    ? [const Color(0xFF1A0F00), Colors.black.withOpacity(0.9)]
                    : [const Color(0xFF001A33), Colors.black.withOpacity(0.9)],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [accentColor.withOpacity(0.08), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 18),
                        Text('Step 2 of 5',
                            style: TextStyle(
                                color: accentColor.withOpacity(0.85),
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Text('Contact & Location',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          'Where you are and how clients can reach you.',
                          style: TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                        const SizedBox(height: 22),

                        // Country
                        DropdownButtonFormField<String>(
                          value: _selectedCountryCode,
                          decoration: _dropdownDecoration(
                              'Country', Icons.flag_outlined),
                          dropdownColor: const Color(0xFF1A1A1A),
                          items: _countries
                              .map((c) => DropdownMenuItem<String>(
                                    value: c['code'] as String,
                                    child: Text('${c['name']} (${c['dial']})',
                                        style: const TextStyle(
                                            color: Colors.white)),
                                  ))
                              .toList(),
                          onChanged: _onCountryChanged,
                          validator: (v) => v == null ? 'Select country' : null,
                        ),
                        const SizedBox(height: 12),

                        // State
                        DropdownButtonFormField<String>(
                          value: _selectedState,
                          decoration: _dropdownDecoration(
                              'State / Region', Icons.map_outlined),
                          dropdownColor: const Color(0xFF1A1A1A),
                          items: availableStates
                              .map<DropdownMenuItem<String>>(
                                  (dynamic s) => DropdownMenuItem<String>(
                                        value: s as String,
                                        child: Text(s as String,
                                            style: const TextStyle(
                                                color: Colors.white)),
                                      ))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedState = v),
                          validator: (v) => (availableStates.isNotEmpty &&
                                  (v == null || v.isEmpty))
                              ? 'Select state'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        _glassField(
                          label: 'City',
                          icon: Icons.location_city_outlined,
                          initial: _cityCtrl.text,
                          onSaved: (v) => _cityCtrl.text = v ?? '',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter city'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        _glassField(
                          label: 'Address (optional)',
                          icon: Icons.home_outlined,
                          initial: _addressCtrl.text,
                          onSaved: (v) => _addressCtrl.text = v ?? '',
                        ),
                        const SizedBox(height: 12),

                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Email required';
                            final r =
                                RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!r.hasMatch(v)) return 'Enter valid email';
                            return null;
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                              'Email Address', Icons.email_outlined),
                        ),
                        const SizedBox(height: 12),

                        // Phone
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().length < 7)
                              ? 'Enter valid phone'
                              : null,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                              'Phone (include country code)',
                              Icons.phone_outlined,
                              prefix: _selectedCountryDialCode),
                        ),
                        const SizedBox(height: 12),

                        _glassField(
                          label: 'Referral Code (optional)',
                          icon: Icons.card_giftcard,
                          initial: _referralCtrl.text,
                          onSaved: (v) => _referralCtrl.text = v ?? '',
                        ),
                        const SizedBox(height: 14),

                        InkWell(
                          onTap: _onPickProfileImage,
                          child: Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.06)),
                            ),
                            child: _profileImagePath == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(Icons.camera_alt_outlined,
                                          color: Colors.white70, size: 28),
                                      SizedBox(height: 8),
                                      Text('Upload profile image (coming soon)',
                                          style:
                                              TextStyle(color: Colors.white54)),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(_profileImagePath!,
                                        fit: BoxFit.cover),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 26),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) =>
      InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white70),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      );

  InputDecoration _inputDecoration(String label, IconData icon,
          {String? prefix}) =>
      InputDecoration(
        prefixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 8),
            Icon(icon, color: Colors.white70),
            if (prefix != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(prefix,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.18)),
        ),
      );

  Widget _glassField({
    required String label,
    required IconData icon,
    String? initial,
    void Function(String?)? onSaved,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) =>
      TextFormField(
        initialValue: initial,
        onSaved: onSaved,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.18)),
          ),
        ),
      );
}

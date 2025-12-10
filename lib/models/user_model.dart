import 'dart:convert';

/// 🌐 User role definition
enum UserRole { tailor, client }

/// 🧱 Universal User Model — strongly typed & future-safe
class UserModel {
  // ─── Core Info ────────────────────────────────
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password; // ⚠️ Mock only, never store plaintext in prod
  final UserRole role;
  final DateTime createdAt;

  // ─── Location Info ─────────────────────────────
  final String? country;
  final String? state;
  final String? city;
  final String? address;
  final Map<String, double>? geoLocation; // { lat: 0.0, lng: 0.0 }

  // ─── Tailor / Business Info ───────────────────
  final String? businessName;
  final String? businessType; // backward compatibility
  final List<String>? businessTypes; // ✅ multiple types supported
  final String? specialty; // backward compatibility
  final List<String>? specialties; // ✅ multiple specialties supported
  final String? bio;

  // ─── Verification & Referral ──────────────────
  final bool isVerified;
  final String? verificationStatus;
  final String? referralCode;

  // ─── Media / Profile ──────────────────────────
  final String? profileImageUrl;
  final String? shopImageUrl;

  // ─── Metadata & Activity ──────────────────────
  final DateTime? lastLogin;
  final Map<String, dynamic> metadata;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.createdAt,
    this.country,
    this.state,
    this.city,
    this.address,
    this.geoLocation,
    this.businessName,
    this.businessType,
    this.businessTypes,
    this.specialty,
    this.specialties,
    this.bio,
    this.isVerified = false,
    this.verificationStatus,
    this.referralCode,
    this.profileImageUrl,
    this.shopImageUrl,
    this.lastLogin,
    this.metadata = const <String, dynamic>{},
  });

  // ──────────────────────────────────────────────
  // 🔄 FROM JSON (safe, typed & defensive)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final String createdAtString = json['createdAt']?.toString() ?? '';

    // 🗺️ Safe geolocation parsing
    Map<String, double>? parsedGeo;
    if (json['geoLocation'] is Map) {
      parsedGeo = (json['geoLocation'] as Map).map<String, double>(
        (dynamic k, dynamic v) =>
            MapEntry(k.toString(), double.tryParse(v.toString()) ?? 0.0),
      );
    }

    // 🧩 Safe list parsing for multiple selections
    List<String>? _safeStringList(dynamic value) {
      if (value is List) {
        return value.map((dynamic e) => e.toString()).toList();
      }
      if (value is String && value.isNotEmpty) {
        try {
          final dynamic decoded = jsonDecode(value);
          if (decoded is List) {
            return decoded.map((dynamic e) => e.toString()).toList();
          }
        } catch (_) {}
      }
      return null;
    }

    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['displayName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      password: (json['password'] ?? '').toString(),
      role: _parseRole(json['role']),
      createdAt:
          DateTime.tryParse(createdAtString.isEmpty ? '' : createdAtString) ??
              DateTime.now(),
      country: json['country']?.toString(),
      state: json['state']?.toString(),
      city: json['city']?.toString(),
      address: json['address']?.toString(),
      geoLocation: parsedGeo,
      businessName: json['businessName']?.toString(),
      businessType: json['businessType']?.toString(),
      businessTypes: _safeStringList(json['businessTypes']),
      specialty: json['specialty']?.toString(),
      specialties: _safeStringList(json['specialties']),
      bio: json['bio']?.toString(),
      isVerified: json['isVerified'] == true,
      verificationStatus: json['verificationStatus']?.toString(),
      referralCode: json['referralCode']?.toString(),
      profileImageUrl: json['profileImageUrl']?.toString(),
      shopImageUrl: json['shopImageUrl']?.toString(),
      lastLogin: json['lastLogin'] != null
          ? DateTime.tryParse(json['lastLogin'].toString())
          : null,
      metadata: _parseMetadata(json['metadata']),
    );
  }

  // ──────────────────────────────────────────────
  // 🧩 Metadata parser
  static Map<String, dynamic> _parseMetadata(dynamic metadata) {
    if (metadata is Map<String, dynamic>) return metadata;
    if (metadata is String && metadata.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(metadata);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    return <String, dynamic>{};
  }

  // ──────────────────────────────────────────────
  // 🧾 TO JSON (clean & consistent)
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role.name,
        'createdAt': createdAt.toIso8601String(),
        'country': country,
        'state': state,
        'city': city,
        'address': address,
        'geoLocation': geoLocation,
        'businessName': businessName,
        'businessType': businessType,
        'businessTypes': businessTypes,
        'specialty': specialty,
        'specialties': specialties,
        'bio': bio,
        'isVerified': isVerified,
        'verificationStatus': verificationStatus,
        'referralCode': referralCode,
        'profileImageUrl': profileImageUrl,
        'shopImageUrl': shopImageUrl,
        'lastLogin': lastLogin?.toIso8601String(),
        'metadata': metadata,
      };

  // ──────────────────────────────────────────────
  // ✏️ COPYWITH helper
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? password,
    UserRole? role,
    DateTime? createdAt,
    String? country,
    String? state,
    String? city,
    String? address,
    Map<String, double>? geoLocation,
    String? businessName,
    String? businessType,
    List<String>? businessTypes,
    String? specialty,
    List<String>? specialties,
    String? bio,
    bool? isVerified,
    String? verificationStatus,
    String? referralCode,
    String? profileImageUrl,
    String? shopImageUrl,
    DateTime? lastLogin,
    Map<String, dynamic>? metadata,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        password: password ?? this.password,
        role: role ?? this.role,
        createdAt: createdAt ?? this.createdAt,
        country: country ?? this.country,
        state: state ?? this.state,
        city: city ?? this.city,
        address: address ?? this.address,
        geoLocation: geoLocation ?? this.geoLocation,
        businessName: businessName ?? this.businessName,
        businessType: businessType ?? this.businessType,
        businessTypes: businessTypes ?? this.businessTypes,
        specialty: specialty ?? this.specialty,
        specialties: specialties ?? this.specialties,
        bio: bio ?? this.bio,
        isVerified: isVerified ?? this.isVerified,
        verificationStatus: verificationStatus ?? this.verificationStatus,
        referralCode: referralCode ?? this.referralCode,
        profileImageUrl: profileImageUrl ?? this.profileImageUrl,
        shopImageUrl: shopImageUrl ?? this.shopImageUrl,
        lastLogin: lastLogin ?? this.lastLogin,
        metadata: metadata ?? this.metadata,
      );

  // ──────────────────────────────────────────────
  // 🧠 Utilities
  static UserRole _parseRole(dynamic role) {
    if (role is UserRole) return role;
    if (role is String) {
      final lower = role.toLowerCase();
      if (lower.contains('tailor')) return UserRole.tailor;
      if (lower.contains('client')) return UserRole.client;
    }
    return UserRole.client;
  }

  bool get isTailor => role == UserRole.tailor;
  bool get isClient => role == UserRole.client;

  @override
  String toString() =>
      'UserModel(id: $id, name: $name, email: $email, role: ${role.name}, businessTypes: $businessTypes, specialties: $specialties)';
}

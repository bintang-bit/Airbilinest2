import 'package:equatable/equatable.dart';

/// User role enum
enum UserRole {
  admin,
  attending,
  resident,
  nurse,
}

/// User entity for domain layer
class User extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? hospitalId;
  final String? hospitalName;
  final String? wardId;
  final String? wardName;
  final String? profileImageUrl;
  final String? phoneNumber;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.hospitalId,
    this.hospitalName,
    this.wardId,
    this.wardName,
    this.profileImageUrl,
    this.phoneNumber,
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
  });

  /// Get role display name
  String get roleDisplayName {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.attending:
        return 'Attending Physician';
      case UserRole.resident:
        return 'Resident';
      case UserRole.nurse:
        return 'Nurse';
    }
  }

  /// Get short role name (e.g., "Dr." for physicians)
  String get rolePrefix {
    switch (role) {
      case UserRole.attending:
      case UserRole.resident:
        return 'Dr.';
      case UserRole.nurse:
        return 'Ns.';
      case UserRole.admin:
        return '';
    }
  }

  /// Get display name with prefix
  String get displayNameWithRole {
    if (rolePrefix.isEmpty) return fullName;
    return '$rolePrefix $fullName';
  }

  /// Check if user can approve high intensity settings
  bool get canApproveHighIntensity => role == UserRole.attending;

  /// Check if user can manage devices
  bool get canManageDevices =>
      role == UserRole.admin || role == UserRole.attending;

  /// Check if user can start phototherapy
  bool get canStartPhototherapy =>
      role == UserRole.attending ||
      role == UserRole.resident ||
      role == UserRole.nurse;

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        role,
        hospitalId,
        isActive,
      ];

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    UserRole? role,
    String? hospitalId,
    String? hospitalName,
    String? wardId,
    String? wardName,
    String? profileImageUrl,
    String? phoneNumber,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      wardId: wardId ?? this.wardId,
      wardName: wardName ?? this.wardName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}

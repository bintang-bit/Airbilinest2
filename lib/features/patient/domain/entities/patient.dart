import 'package:equatable/equatable.dart';

/// Patient status enum
enum PatientStatus {
  active,
  underPhototherapy,
  discharged,
  critical,
}

/// Patient entity for domain layer
class Patient extends Equatable {
  final String id;
  final String medicalRecordNumber;
  final String fullName;
  final String gender; // 'male' or 'female'
  final DateTime dateOfBirth;
  final int gestationalAgeWeeks;
  final int? gestationalAgeDays;
  final int birthWeightGrams;
  final PatientStatus status;
  final double? latestTsb;
  final DateTime? latestTsbDate;
  final String? hospitalId;
  final String? wardId;
  final String? bedNumber;
  final List<String> riskFactors;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Patient({
    required this.id,
    required this.medicalRecordNumber,
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    required this.gestationalAgeWeeks,
    this.gestationalAgeDays,
    required this.birthWeightGrams,
    required this.status,
    this.latestTsb,
    this.latestTsbDate,
    this.hospitalId,
    this.wardId,
    this.bedNumber,
    this.riskFactors = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate postnatal age in hours
  int get postnatalAgeHours {
    return DateTime.now().difference(dateOfBirth).inHours;
  }

  /// Calculate postnatal age in days
  int get postnatalAgeDays {
    return DateTime.now().difference(dateOfBirth).inDays;
  }

  /// Check if patient has any risk factors
  bool get hasRiskFactors => riskFactors.isNotEmpty;

  /// Check if patient is preterm (GA < 37 weeks)
  bool get isPreterm => gestationalAgeWeeks < 37;

  /// Check if patient is term (GA >= 37 weeks)
  bool get isTerm => gestationalAgeWeeks >= 37;

  /// Check if patient is VLBW (< 1500g)
  bool get isVeryLowBirthWeight => birthWeightGrams < 1500;

  /// Check if patient is LBW (< 2500g)
  bool get isLowBirthWeight => birthWeightGrams < 2500;

  /// Get status display name
  String get statusDisplayName {
    switch (status) {
      case PatientStatus.active:
        return 'Active';
      case PatientStatus.underPhototherapy:
        return 'Under Phototherapy';
      case PatientStatus.discharged:
        return 'Discharged';
      case PatientStatus.critical:
        return 'Critical';
    }
  }

  @override
  List<Object?> get props => [
        id,
        medicalRecordNumber,
        fullName,
        gender,
        dateOfBirth,
        gestationalAgeWeeks,
        birthWeightGrams,
        status,
        latestTsb,
      ];

  Patient copyWith({
    String? id,
    String? medicalRecordNumber,
    String? fullName,
    String? gender,
    DateTime? dateOfBirth,
    int? gestationalAgeWeeks,
    int? gestationalAgeDays,
    int? birthWeightGrams,
    PatientStatus? status,
    double? latestTsb,
    DateTime? latestTsbDate,
    String? hospitalId,
    String? wardId,
    String? bedNumber,
    List<String>? riskFactors,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Patient(
      id: id ?? this.id,
      medicalRecordNumber: medicalRecordNumber ?? this.medicalRecordNumber,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gestationalAgeWeeks: gestationalAgeWeeks ?? this.gestationalAgeWeeks,
      gestationalAgeDays: gestationalAgeDays ?? this.gestationalAgeDays,
      birthWeightGrams: birthWeightGrams ?? this.birthWeightGrams,
      status: status ?? this.status,
      latestTsb: latestTsb ?? this.latestTsb,
      latestTsbDate: latestTsbDate ?? this.latestTsbDate,
      hospitalId: hospitalId ?? this.hospitalId,
      wardId: wardId ?? this.wardId,
      bedNumber: bedNumber ?? this.bedNumber,
      riskFactors: riskFactors ?? this.riskFactors,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

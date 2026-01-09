import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/patient.dart';

/// Mock patient data for demo
final List<Patient> _mockPatients = [
  Patient(
    id: 'p-001',
    medicalRecordNumber: 'MRN-2026001',
    fullName: 'Baby Ahmad',
    gender: 'male',
    dateOfBirth: DateTime.now().subtract(const Duration(hours: 48)),
    gestationalAgeWeeks: 38,
    birthWeightGrams: 3200,
    status: PatientStatus.active,
    latestTsb: 12.5,
    latestTsbDate: DateTime.now().subtract(const Duration(hours: 2)),
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-01',
    riskFactors: [],
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now(),
  ),
  Patient(
    id: 'p-002',
    medicalRecordNumber: 'MRN-2026002',
    fullName: 'Baby Siti',
    gender: 'female',
    dateOfBirth: DateTime.now().subtract(const Duration(hours: 36)),
    gestationalAgeWeeks: 35,
    gestationalAgeDays: 3,
    birthWeightGrams: 2100,
    status: PatientStatus.underPhototherapy,
    latestTsb: 16.8,
    latestTsbDate: DateTime.now().subtract(const Duration(hours: 1)),
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-02',
    riskFactors: ['g6pd_deficiency'],
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    updatedAt: DateTime.now(),
  ),
  Patient(
    id: 'p-003',
    medicalRecordNumber: 'MRN-2026003',
    fullName: 'Baby Budi',
    gender: 'male',
    dateOfBirth: DateTime.now().subtract(const Duration(hours: 72)),
    gestationalAgeWeeks: 40,
    birthWeightGrams: 3500,
    status: PatientStatus.active,
    latestTsb: 8.2,
    latestTsbDate: DateTime.now().subtract(const Duration(hours: 4)),
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-03',
    riskFactors: [],
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    updatedAt: DateTime.now(),
  ),
  Patient(
    id: 'p-004',
    medicalRecordNumber: 'MRN-2026004',
    fullName: 'Baby Dewi',
    gender: 'female',
    dateOfBirth: DateTime.now().subtract(const Duration(hours: 24)),
    gestationalAgeWeeks: 34,
    birthWeightGrams: 1800,
    status: PatientStatus.critical,
    latestTsb: 19.5,
    latestTsbDate: DateTime.now().subtract(const Duration(minutes: 30)),
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-04',
    riskFactors: ['hemolysis', 'abo_rh_incompatibility'],
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    updatedAt: DateTime.now(),
  ),
  Patient(
    id: 'p-005',
    medicalRecordNumber: 'MRN-2026005',
    fullName: 'Baby Eko',
    gender: 'male',
    dateOfBirth: DateTime.now().subtract(const Duration(hours: 120)),
    gestationalAgeWeeks: 39,
    birthWeightGrams: 3100,
    status: PatientStatus.discharged,
    latestTsb: 6.5,
    latestTsbDate: DateTime.now().subtract(const Duration(days: 1)),
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: null,
    riskFactors: [],
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now(),
  ),
];

/// Patients provider - returns list with mock data
final patientsProvider = FutureProvider<List<Patient>>((ref) async {
  // Simulate API delay
  await Future.delayed(const Duration(milliseconds: 800));
  return _mockPatients;
});

/// Active patients provider
final activePatientsProvider = Provider<List<Patient>>((ref) {
  final patientsAsync = ref.watch(patientsProvider);
  return patientsAsync.when(
    data: (patients) => patients
        .where((p) =>
            p.status == PatientStatus.active ||
            p.status == PatientStatus.underPhototherapy ||
            p.status == PatientStatus.critical)
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Patients under phototherapy
final patientsUnderPhototherapyProvider = Provider<List<Patient>>((ref) {
  final patientsAsync = ref.watch(patientsProvider);
  return patientsAsync.when(
    data: (patients) =>
        patients.where((p) => p.status == PatientStatus.underPhototherapy).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Patient by ID provider
final patientByIdProvider =
    FutureProvider.family<Patient?, String>((ref, id) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return _mockPatients.cast<Patient?>().firstWhere(
        (p) => p?.id == id,
        orElse: () => null,
      );
});

/// Search filter state
final patientSearchQueryProvider = StateProvider<String>((ref) => '');

/// Filter state (all, active, discharged)
final patientFilterProvider = StateProvider<String>((ref) => 'all');

/// Filtered patients
final filteredPatientsProvider = Provider<List<Patient>>((ref) {
  final patientsAsync = ref.watch(patientsProvider);
  final query = ref.watch(patientSearchQueryProvider).toLowerCase();
  final filter = ref.watch(patientFilterProvider);

  return patientsAsync.when(
    data: (patients) {
      var filtered = patients;

      // Apply status filter
      switch (filter) {
        case 'active':
          filtered = filtered
              .where((p) =>
                  p.status == PatientStatus.active ||
                  p.status == PatientStatus.underPhototherapy ||
                  p.status == PatientStatus.critical)
              .toList();
          break;
        case 'discharged':
          filtered =
              filtered.where((p) => p.status == PatientStatus.discharged).toList();
          break;
      }

      // Apply search filter
      if (query.isNotEmpty) {
        filtered = filtered
            .where((p) =>
                p.fullName.toLowerCase().contains(query) ||
                p.medicalRecordNumber.toLowerCase().contains(query))
            .toList();
      }

      return filtered;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

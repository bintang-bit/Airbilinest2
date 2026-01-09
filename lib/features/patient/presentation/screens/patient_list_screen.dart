import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/patient.dart';
import '../providers/patient_provider.dart';
import 'patient_detail_screen.dart';

/// Patient list screen following PRD-003 layout
class PatientListScreen extends ConsumerWidget {
  const PatientListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientsAsync = ref.watch(patientsProvider);
    final filteredPatients = ref.watch(filteredPatientsProvider);
    final searchQuery = ref.watch(patientSearchQueryProvider);
    final currentFilter = ref.watch(patientFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'patients')),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr(ref, 'addPatientFormComingSoon'))),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.surface,
            child: CustomTextField(
              hint: tr(ref, 'searchPatient'),
              prefixIcon: Icons.search,
              onChanged: (value) {
                ref.read(patientSearchQueryProvider.notifier).state = value;
              },
            ),
          ),

          // Filter tabs
          Container(
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: _FilterTab(
                    label: tr(ref, 'all'),
                    isSelected: currentFilter == 'all',
                    onTap: () {
                      ref.read(patientFilterProvider.notifier).state = 'all';
                    },
                  ),
                ),
                Expanded(
                  child: _FilterTab(
                    label: tr(ref, 'active'),
                    isSelected: currentFilter == 'active',
                    onTap: () {
                      ref.read(patientFilterProvider.notifier).state = 'active';
                    },
                  ),
                ),
                Expanded(
                  child: _FilterTab(
                    label: tr(ref, 'discharged'),
                    isSelected: currentFilter == 'discharged',
                    onTap: () {
                      ref.read(patientFilterProvider.notifier).state =
                          'discharged';
                    },
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Patient list
          Expanded(
            child: patientsAsync.when(
              data: (patients) {
                if (filteredPatients.isEmpty) {
                  if (searchQuery.isNotEmpty) {
                    return NoSearchResultsWidget(
                      query: searchQuery,
                      onClear: () {
                        ref.read(patientSearchQueryProvider.notifier).state = '';
                      },
                    );
                  }
                  return const NoPatientsWidget();
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(patientsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    itemCount: filteredPatients.length,
                    itemBuilder: (context, index) {
                      final patient = filteredPatients[index];
                      return PatientCard(
                        patient: patient,
                        showLatestTSB: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PatientDetailScreen(patient: patient),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: LoadingIndicator()),
              error: (error, stack) => AppErrorWidget(
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(patientsProvider);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.button.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

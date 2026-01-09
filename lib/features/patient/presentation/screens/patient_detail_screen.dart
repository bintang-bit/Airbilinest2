import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../bilinorm/presentation/screens/bilinorm_input_screen.dart';
import '../../domain/entities/patient.dart';

/// Patient detail screen showing full patient information
class PatientDetailScreen extends ConsumerWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(patient.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit patient coming soon')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Patient header card
            _PatientHeaderCard(patient: patient),
            const SizedBox(height: AppSpacing.md),

            // Clinical info
            _ClinicalInfoCard(patient: patient),
            const SizedBox(height: AppSpacing.md),

            // TSB History (placeholder)
            _TSBHistoryCard(patient: patient),
            const SizedBox(height: AppSpacing.md),

            // Active Treatment
            if (patient.status == PatientStatus.underPhototherapy)
              _ActiveTreatmentCard(patient: patient),
            const SizedBox(height: AppSpacing.lg),

            // Action buttons
            CustomButton(
              label: 'NEW BILINORM CALCULATION',
              icon: Icons.calculate,
              isFullWidth: true,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BiliNormInputScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            CustomButton(
              label: 'VIEW TSB HISTORY',
              icon: Icons.timeline,
              variant: ButtonVariant.outline,
              isFullWidth: true,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('TSB history coming soon')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientHeaderCard extends StatelessWidget {
  final Patient patient;

  const _PatientHeaderCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                patient.fullName.substring(0, 1).toUpperCase(),
                style: AppTextStyles.h2.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(patient.fullName, style: AppTextStyles.h3),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'MRN: ${patient.medicalRecordNumber}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _StatusBadge(status: patient.status),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        patient.gender == 'male' ? '♂ Male' : '♀ Female',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final PatientStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case PatientStatus.active:
        color = AppColors.primary;
        label = 'Active';
        break;
      case PatientStatus.underPhototherapy:
        color = AppColors.secondary;
        label = 'Under PT';
        break;
      case PatientStatus.discharged:
        color = AppColors.textSecondary;
        label = 'Discharged';
        break;
      case PatientStatus.critical:
        color = AppColors.error;
        label = 'Critical';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.round),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ClinicalInfoCard extends StatelessWidget {
  final Patient patient;

  const _ClinicalInfoCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Clinical Information', style: AppTextStyles.h4),
            const Divider(),
            _InfoRow(
              label: 'Date of Birth',
              value: AppDateUtils.formatDate(patient.dateOfBirth),
            ),
            _InfoRow(
              label: 'Postnatal Age',
              value: AppDateUtils.formatPostnatalAge(patient.dateOfBirth),
            ),
            _InfoRow(
              label: 'Gestational Age',
              value: '${patient.gestationalAgeWeeks}w ${patient.gestationalAgeDays ?? 0}d',
            ),
            _InfoRow(
              label: 'Birth Weight',
              value: '${patient.birthWeightGrams} g',
            ),
            if (patient.riskFactors.isNotEmpty)
              _InfoRow(
                label: 'Risk Factors',
                value: patient.riskFactors.join(', '),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _TSBHistoryCard extends StatelessWidget {
  final Patient patient;

  const _TSBHistoryCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Latest TSB', style: AppTextStyles.h4),
                if (patient.latestTsb != null && patient.latestTsbDate != null)
                  Text(
                    _formatRelativeTime(patient.latestTsbDate!),
                    style: AppTextStyles.caption,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (patient.latestTsb != null)
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: _getTsbColor(patient.latestTsb!).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppBorderRadius.md),
                    ),
                    child: Column(
                      children: [
                        Text(
                          Formatters.formatTsb(patient.latestTsb!, includeUnit: false),
                          style: AppTextStyles.dataValueLarge.copyWith(
                            color: _getTsbColor(patient.latestTsb!),
                          ),
                        ),
                        Text('mg/dL', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getTsbStatus(patient.latestTsb!),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _getTsbColor(patient.latestTsb!),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Based on postnatal age and risk factors',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              const Center(
                child: Text('No TSB readings yet'),
              ),
          ],
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} hours ago';
    } else {
      return '${diff.inDays} days ago';
    }
  }

  Color _getTsbColor(double tsb) {
    if (tsb < 10) return AppColors.normal;
    if (tsb < 15) return AppColors.observe;
    if (tsb < 20) return AppColors.warning;
    return AppColors.error;
  }

  String _getTsbStatus(double tsb) {
    if (tsb < 10) return 'Within Safe Range';
    if (tsb < 15) return 'Observe Closely';
    if (tsb < 20) return 'Consider Phototherapy';
    return 'Treatment Required';
  }
}

class _ActiveTreatmentCard extends StatelessWidget {
  final Patient patient;

  const _ActiveTreatmentCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.secondary.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
              ),
              child: const Icon(
                Icons.wb_sunny,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Phototherapy',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                  Text(
                    'Session in progress',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.secondary),
          ],
        ),
      ),
    );
  }
}

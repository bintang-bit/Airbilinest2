import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/text_styles.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../features/patient/domain/entities/patient.dart';

/// Patient card widget following PRD-003 design specification
class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;
  final bool showLatestTSB;
  final bool compact;

  const PatientCard({
    super.key,
    required this.patient,
    this.onTap,
    this.showLatestTSB = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: compact ? AppSpacing.xs : AppSpacing.sm,
      ),
      elevation: AppElevation.low,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        child: Padding(
          padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.md),
          child: Row(
            children: [
              // Baby icon with gestational age badge
              _buildAvatar(),
              SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),

              // Patient info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.fullName,
                      style: compact ? AppTextStyles.bodyMedium : AppTextStyles.h4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'MRN: ${patient.medicalRecordNumber}',
                      style: AppTextStyles.caption,
                    ),
                    if (!compact) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _buildInfoRow(
                        Icons.calendar_today,
                        AppDateUtils.formatPostnatalAge(patient.dateOfBirth),
                      ),
                      _buildInfoRow(
                        Icons.monitor_weight,
                        Formatters.formatWeight(patient.birthWeightGrams),
                      ),
                    ],
                  ],
                ),
              ),

              // Latest TSB if available
              if (showLatestTSB && patient.latestTsb != null) ...[
                const SizedBox(width: AppSpacing.sm),
                _buildTSBIndicator(patient.latestTsb!),
              ],

              // Status indicator and chevron
              const SizedBox(width: AppSpacing.sm),
              _buildStatusDot(),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: compact ? 20 : 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final size = compact ? 40.0 : 56.0;
    final iconSize = compact ? 24.0 : 32.0;
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: patient.gender == 'male'
            ? AppColors.maleLight
            : AppColors.femaleLight,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.child_care,
            size: iconSize,
            color: patient.gender == 'male'
                ? AppColors.male
                : AppColors.female,
          ),
          // GA badge
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Text(
                '${patient.gestationalAgeWeeks}w',
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontSize: compact ? 8 : 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(text, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildTSBIndicator(double tsbLevel) {
    final color = _getTsbColor(tsbLevel);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(color: color, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tsbLevel.toStringAsFixed(1),
            style: AppTextStyles.dataValueSmall.copyWith(
              color: color,
            ),
          ),
          Text(
            'mg/dL',
            style: AppTextStyles.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot() {
    final status = patient.status;
    Color color;
    
    switch (status) {
      case PatientStatus.active:
        color = patient.latestTsb != null && patient.latestTsb! > 15
            ? AppColors.error
            : patient.latestTsb != null && patient.latestTsb! > 12
                ? AppColors.warning
                : AppColors.normal;
        break;
      case PatientStatus.underPhototherapy:
        color = AppColors.warning;
        break;
      case PatientStatus.discharged:
        color = AppColors.normal;
        break;
      case PatientStatus.critical:
        color = AppColors.critical;
        break;
    }

    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Color _getTsbColor(double tsbLevel) {
    if (tsbLevel < 12) {
      return AppColors.normal;
    } else if (tsbLevel < 15) {
      return AppColors.warning;
    } else {
      return AppColors.error;
    }
  }
}

/// Compact patient card for lists
class PatientCardCompact extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;

  const PatientCardCompact({
    super.key,
    required this.patient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PatientCard(
      patient: patient,
      onTap: onTap,
      showLatestTSB: true,
      compact: true,
    );
  }
}

/// Patient list tile for dashboard recent patients
class PatientListTile extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;

  const PatientListTile({
    super.key,
    required this.patient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: patient.gender == 'male'
            ? AppColors.maleLight
            : AppColors.femaleLight,
        child: Icon(
          Icons.child_care,
          color: patient.gender == 'male'
              ? AppColors.male
              : AppColors.female,
        ),
      ),
      title: Text(
        patient.fullName,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${AppDateUtils.formatPostnatalAge(patient.dateOfBirth)} old | ${patient.gestationalAgeWeeks}w | ${Formatters.formatWeight(patient.birthWeightGrams)}',
        style: AppTextStyles.caption,
      ),
      trailing: patient.latestTsb != null
          ? _TsbBadge(value: patient.latestTsb!)
          : null,
      onTap: onTap,
    );
  }
}

class _TsbBadge extends StatelessWidget {
  final double value;

  const _TsbBadge({required this.value});

  @override
  Widget build(BuildContext context) {
    final color = value < 12
        ? AppColors.normal
        : value < 15
            ? AppColors.warning
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value.toStringAsFixed(1),
            style: AppTextStyles.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Icon(
            value >= 15 ? Icons.warning : value >= 12 ? Icons.info : Icons.check,
            size: 14,
            color: color,
          ),
        ],
      ),
    );
  }
}

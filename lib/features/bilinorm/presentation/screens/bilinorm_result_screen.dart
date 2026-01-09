import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/bilinorm.dart';
import '../../domain/services/emr_service.dart';
import '../widgets/nomogram_chart.dart';

/// BiliNorm result screen following PRD-003 layout
class BiliNormResultScreen extends ConsumerStatefulWidget {
  final BiliNormResult result;

  const BiliNormResultScreen({super.key, required this.result});

  @override
  ConsumerState<BiliNormResultScreen> createState() => _BiliNormResultScreenState();
}

class _BiliNormResultScreenState extends ConsumerState<BiliNormResultScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'bilinormResult')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareResult(context),
          ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: () => _saveToEmr(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Recommendation Card
            _RecommendationCard(result: widget.result),
            const SizedBox(height: AppSpacing.md),

            // Threshold Values Card
            _ThresholdCard(result: widget.result),
            const SizedBox(height: AppSpacing.md),

            // Nomogram Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bilirubin Nomogram', style: AppTextStyles.h4),
                    const SizedBox(height: AppSpacing.md),
                    NomogramChart(result: widget.result),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ABE Risk Assessment
            _RiskCard(result: widget.result),
            const SizedBox(height: AppSpacing.md),

            // Recommended Actions
            _ActionsCard(result: widget.result),
            const SizedBox(height: AppSpacing.lg),

            // Action Buttons
            if (widget.result.recommendation == TreatmentRecommendation.startPt ||
                widget.result.recommendation == TreatmentRecommendation.intensivePt)
              SuccessButton(
                label: tr(ref, 'startPhototherapy'),
                icon: Icons.play_arrow,
                isFullWidth: true,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Phototherapy session will begin'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
              ),
            const SizedBox(height: AppSpacing.sm),
            CustomButton(
              label: _isSaving ? 'SAVING...' : tr(ref, 'saveToEmr'),
              icon: _isSaving ? null : Icons.save_alt,
              variant: ButtonVariant.outline,
              isFullWidth: true,
              onPressed: _isSaving ? null : () => _saveToEmr(context),
            ),
          ],
        ),
      ),
    );
  }

  void _shareResult(BuildContext context) {
    final report = _generateReport(widget.result);
    Share.share(report);
  }

  String _formatPostnatalAge(int hours) {
    if (hours < 24) {
      return '$hours h';
    }
    final days = hours ~/ 24;
    final remainingHours = hours % 24;
    return '${days}d ${remainingHours}h';
  }

  String _generateReport(BiliNormResult result) {
    final now = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final postnatalAge = _formatPostnatalAge(result.input.postnatalAgeHours);
    final actionsList = result.recommendedActions.map((a) => '   ✓ $a').join('\n');
    final riskFactors = result.input.riskFactors.isEmpty 
        ? 'None' 
        : result.input.riskFactors.join(', ');

    return '''
═══════════════════════════════
  BILINORM CALCULATION REPORT
═══════════════════════════════

📊 RESULT: ${result.recommendationDisplayName}

📋 PATIENT DATA:
   • Gestational Age: ${Formatters.formatGestationalAge(result.input.gestationalAgeWeeks, days: result.input.gestationalAgeDays)}
   • Postnatal Age: $postnatalAge
   • Birth Weight: ${Formatters.formatWeight(result.input.birthWeightGrams)}
   • Risk Factors: $riskFactors

🔬 TSB LEVEL: ${Formatters.formatTsb(result.input.tsbLevel)}

📏 THRESHOLDS:
   • Phototherapy: ${Formatters.formatTsb(result.ptThreshold)}
   • Exchange: ${Formatters.formatTsb(result.exchangeThreshold)}

⚠️ RISK ASSESSMENT:
   • ABE Risk: ${result.abeRisk}
   • BIND-M Score: ${result.bindMScore}/9

📝 RECOMMENDED ACTIONS:
$actionsList

───────────────────────────────
Generated by AirBilinest
Time: $now
''';
  }

  Future<void> _saveToEmr(BuildContext context) async {
    setState(() => _isSaving = true);
    
    try {
      final emrService = ref.read(emrServiceProvider);
      await emrService.saveBiliNormResult(widget.result);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Result successfully saved to EMR'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save to EMR: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

class _RecommendationCard extends ConsumerWidget {
  final BiliNormResult result;

  const _RecommendationCard({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _getRecommendationColor(result.recommendation);
    
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Icon(
              _getRecommendationIcon(result.recommendation),
              color: color,
              size: 48,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              result.recommendationDisplayName,
              style: AppTextStyles.h3.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getRecommendationColor(TreatmentRecommendation rec) {
    switch (rec) {
      case TreatmentRecommendation.noTreatment:
        return AppColors.success;
      case TreatmentRecommendation.observe:
        return AppColors.info;
      case TreatmentRecommendation.startPt:
        return AppColors.primary;
      case TreatmentRecommendation.intensivePt:
      case TreatmentRecommendation.considerExchange:
        return AppColors.error;
    }
  }

  IconData _getRecommendationIcon(TreatmentRecommendation rec) {
    switch (rec) {
      case TreatmentRecommendation.noTreatment:
        return Icons.check_circle_outline;
      case TreatmentRecommendation.observe:
        return Icons.remove_red_eye_outlined;
      case TreatmentRecommendation.startPt:
      case TreatmentRecommendation.intensivePt:
        return Icons.wb_sunny_outlined;
      case TreatmentRecommendation.considerExchange:
        return Icons.warning_amber_rounded;
    }
  }
}

class _ThresholdCard extends ConsumerWidget {
  final BiliNormResult result;

  const _ThresholdCard({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'treatmentThresholds'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _ThresholdItem(
                    label: tr(ref, 'ptThreshold'),
                    value: '${result.ptThreshold.toStringAsFixed(1)} mg/dL',
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _ThresholdItem(
                    label: tr(ref, 'exchangeThreshold'),
                    value: '${result.exchangeThreshold.toStringAsFixed(1)} mg/dL',
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThresholdItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ThresholdItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h3.copyWith(color: color),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RiskCard extends ConsumerWidget {
  final BiliNormResult result;

  const _RiskCard({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'riskAssessment'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            _buildRiskRow('Neurotoxicity Risk (ABE)', result.abeRisk),
            const Divider(),
            _buildRiskRow('BIND-M Score', '${result.bindMScore}'),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ActionsCard extends ConsumerWidget {
  final BiliNormResult result;

  const _ActionsCard({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'recommendedActions'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            if (result.recommendedActions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Text('No specific actions required.'),
              )
            else
              ...result.recommendedActions.map((action) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.arrow_right, color: AppColors.primary),
                    Expanded(
                      child: Text(action, style: AppTextStyles.bodyMedium),
                    ),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }
}

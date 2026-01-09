import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/validation.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/bilinorm.dart';
import '../../domain/usecases/calculate_bilinorm.dart';
import 'bilinorm_result_screen.dart';

/// BiliNorm input screen following PRD-003 layout
class BiliNormInputScreen extends ConsumerStatefulWidget {
  final String? patientId;

  const BiliNormInputScreen({super.key, this.patientId});

  @override
  ConsumerState<BiliNormInputScreen> createState() => _BiliNormInputScreenState();
}

class _BiliNormInputScreenState extends ConsumerState<BiliNormInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tsbController = TextEditingController();
  final _birthWeightController = TextEditingController();
  final _albumniController = TextEditingController();

  DateTime _measurementTime = DateTime.now();
  DateTime _dateOfBirth = DateTime.now().subtract(const Duration(hours: 48));
  int _gestationalAgeWeeks = 38;
  int _gestationalAgeDays = 0;
  final Set<String> _selectedRiskFactors = {};
  bool _useMmol = false;

  @override
  void dispose() {
    _tsbController.dispose();
    _birthWeightController.dispose();
    _albumniController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'bilinormCalculation')),
        actions: [
          TextButton(
            onPressed: _resetForm,
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TSB Input Card
              _buildTsbCard(),
              const SizedBox(height: AppSpacing.md),

              // Patient Info Card
              _buildPatientInfoCard(),
              const SizedBox(height: AppSpacing.md),

              // Risk Factors Card
              _buildRiskFactorsCard(),
              const SizedBox(height: AppSpacing.md),

              // Optional Fields Card
              _buildOptionalFieldsCard(),
              const SizedBox(height: AppSpacing.lg),

              // Calculate Button
              CustomButton(
                label: tr(ref, 'calculate'),
                icon: Icons.calculate,
                isFullWidth: true,
                size: ButtonSize.large,
                onPressed: _handleCalculate,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTsbCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(tr(ref, 'tsbValue'), style: AppTextStyles.h4),
                const Spacer(),
                _buildUnitToggle(),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CustomTextField(
              controller: _tsbController,
              hint: _useMmol ? '${tr(ref, 'enterTsbValue')} (μmol/L)' : '${tr(ref, 'enterTsbValue')} (mg/dL)',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: Icons.science,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'TSB level is required';
                }
                final tsb = double.tryParse(value);
                if (tsb == null) return 'Invalid number';
                if (_useMmol) {
                  // Convert to mg/dL for validation
                  final mgDl = tsb / AppConstants.mgDlToUmolL;
                  return ValidationUtils.validateTsb(mgDl);
                }
                return ValidationUtils.validateTsb(tsb);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _buildDateTimePicker(
              label: 'Measurement Date/Time',
              value: _measurementTime,
              onChanged: (dt) => setState(() => _measurementTime = dt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitToggle() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _UnitButton(
            label: 'mg/dL',
            isSelected: !_useMmol,
            onTap: () => setState(() => _useMmol = false),
          ),
          _UnitButton(
            label: 'μmol/L',
            isSelected: _useMmol,
            onTap: () => setState(() => _useMmol = true),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'patientInfo'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            _buildDateTimePicker(
              label: tr(ref, 'dateOfBirth'),
              value: _dateOfBirth,
              onChanged: (dt) => setState(() => _dateOfBirth = dt),
              showTime: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              tr(ref, 'gestationalAge'),
              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown(
                    value: _gestationalAgeWeeks,
                    items: List.generate(
                      21,
                      (i) => i + 24,
                    ),
                    suffix: 'weeks',
                    onChanged: (v) => setState(() => _gestationalAgeWeeks = v),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _buildDropdown(
                    value: _gestationalAgeDays,
                    items: List.generate(7, (i) => i),
                    suffix: 'days',
                    onChanged: (v) => setState(() => _gestationalAgeDays = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CustomTextField(
              label: '${tr(ref, 'birthWeight')} (grams)',
              controller: _birthWeightController,
              hint: 'Enter birth weight',
              keyboardType: TextInputType.number,
              prefixIcon: Icons.monitor_weight,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Birth weight is required';
                }
                final weight = int.tryParse(value);
                if (weight == null) return 'Invalid number';
                return ValidationUtils.validateBirthWeight(weight);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskFactorsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'riskFactors'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Select all that apply',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            ...RiskFactors.all.map((factor) => CheckboxListTile(
                  title: Text(RiskFactors.getDisplayName(factor)),
                  value: _selectedRiskFactors.contains(factor),
                  onChanged: (selected) {
                    setState(() {
                      if (selected ?? false) {
                        _selectedRiskFactors.add(factor);
                      } else {
                        _selectedRiskFactors.remove(factor);
                      }
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionalFieldsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Optional', style: AppTextStyles.h4),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  ),
                  child: Text(
                    'Optional',
                    style: AppTextStyles.caption.copyWith(color: AppColors.info),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CustomTextField(
              label: 'Albumin Level (g/L)',
              controller: _albumniController,
              hint: 'Enter albumin level',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: Icons.water_drop,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimePicker({
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
    bool showTime = true,
  }) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime.now(),
        );
        if (date != null && showTime && mounted) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(value),
          );
          if (time != null) {
            onChanged(DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            ));
          }
        } else if (date != null) {
          onChanged(date);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          showTime
              ? '${value.day}/${value.month}/${value.year} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}'
              : '${value.day}/${value.month}/${value.year}',
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required int value,
    required List<int> items,
    required String suffix,
    required ValueChanged<int> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      value: value,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        suffixText: suffix,
      ),
      items: items
          .map((i) => DropdownMenuItem(value: i, child: Text('$i')))
          .toList(),
      onChanged: (v) => onChanged(v!),
    );
  }

  void _handleCalculate() {
    if (_formKey.currentState?.validate() ?? false) {
      double tsbMgDl = double.parse(_tsbController.text);
      if (_useMmol) {
        tsbMgDl = tsbMgDl / AppConstants.mgDlToUmolL;
      }

      final input = BiliNormInput(
        tsbLevel: tsbMgDl,
        measurementTime: _measurementTime,
        dateOfBirth: _dateOfBirth,
        gestationalAgeWeeks: _gestationalAgeWeeks,
        gestationalAgeDays: _gestationalAgeDays,
        birthWeightGrams: int.parse(_birthWeightController.text),
        riskFactors: _selectedRiskFactors.toList(),
        albuminLevel: _albumniController.text.isNotEmpty
            ? double.tryParse(_albumniController.text)
            : null,
      );

      final calculator = CalculateBiliNorm();
      final result = calculator.call(input);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BiliNormResultScreen(result: result),
        ),
      );
    }
  }

  void _resetForm() {
    _tsbController.clear();
    _birthWeightController.clear();
    _albumniController.clear();
    setState(() {
      _measurementTime = DateTime.now();
      _dateOfBirth = DateTime.now().subtract(const Duration(hours: 48));
      _gestationalAgeWeeks = 38;
      _gestationalAgeDays = 0;
      _selectedRiskFactors.clear();
      _useMmol = false;
    });
  }
}

class _UnitButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnitButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

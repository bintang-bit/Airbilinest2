import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/widgets.dart';

/// Units settings provider
final tsbUnitProvider = StateProvider<String>((ref) => 'mg/dL');
final weightUnitProvider = StateProvider<String>((ref) => 'g');
final temperatureUnitProvider = StateProvider<String>((ref) => '°C');

/// Units settings screen
class UnitsScreen extends ConsumerWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Units'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Measurement Units', style: AppTextStyles.h4),
                  const Divider(),
                  _UnitSelector(
                    label: 'TSB Level',
                    options: ['mg/dL', 'μmol/L'],
                    provider: tsbUnitProvider,
                  ),
                  _UnitSelector(
                    label: 'Weight',
                    options: ['g', 'kg', 'lb'],
                    provider: weightUnitProvider,
                  ),
                  _UnitSelector(
                    label: 'Temperature',
                    options: ['°C', '°F'],
                    provider: temperatureUnitProvider,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, 
                        size: 20, 
                        color: AppColors.info,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Note', style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      )),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Changing units will automatically convert displayed values. '
                    'BiliNorm calculations always use mg/dL internally for accuracy.',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitSelector extends ConsumerWidget {
  final String label;
  final List<String> options;
  final StateProvider<String> provider;

  const _UnitSelector({
    required this.label,
    required this.options,
    required this.provider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedUnit = ref.watch(provider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          SegmentedButton<String>(
            segments: options.map((option) => ButtonSegment(
              value: option,
              label: Text(option, style: const TextStyle(fontSize: 12)),
            )).toList(),
            selected: {selectedUnit},
            onSelectionChanged: (selected) {
              ref.read(provider.notifier).state = selected.first;
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}

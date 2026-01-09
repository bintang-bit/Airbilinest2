import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/l10n/translations.dart';
import '../providers/language_provider.dart';

/// Language selection screen
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'language')),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: AppLocales.supportedLocales.length,
        itemBuilder: (context, index) {
          final locale = AppLocales.supportedLocales[index];
          final isSelected = currentLocale.languageCode == locale.languageCode;

          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ListTile(
              leading: Text(
                AppLocales.getFlag(locale),
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(
                AppLocales.getDisplayName(locale),
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : const Icon(Icons.circle_outlined, color: AppColors.divider),
              onTap: () {
                ref.read(languageProvider.notifier).setLocale(locale);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tr(ref, 'languageChanged')),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';

/// Notifications settings provider
final pushNotificationsProvider = StateProvider<bool>((ref) => true);
final emailNotificationsProvider = StateProvider<bool>((ref) => true);
final smsNotificationsProvider = StateProvider<bool>((ref) => false);
final criticalAlertsProvider = StateProvider<bool>((ref) => true);
final sessionRemindersProvider = StateProvider<bool>((ref) => true);

/// Notifications settings screen
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Push notifications
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text('Push Notifications', style: AppTextStyles.h4),
                ),
                _NotificationToggle(
                  title: 'Enable Push Notifications',
                  subtitle: 'Receive alerts on your device',
                  provider: pushNotificationsProvider,
                ),
                _NotificationToggle(
                  title: 'Critical Alerts',
                  subtitle: 'High TSB levels and urgent notifications',
                  provider: criticalAlertsProvider,
                ),
                _NotificationToggle(
                  title: 'Session Reminders',
                  subtitle: 'Phototherapy session updates',
                  provider: sessionRemindersProvider,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Other notifications
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text('Other Notifications', style: AppTextStyles.h4),
                ),
                _NotificationToggle(
                  title: 'Email Notifications',
                  subtitle: 'Daily reports and summaries',
                  provider: emailNotificationsProvider,
                ),
                _NotificationToggle(
                  title: 'SMS Notifications',
                  subtitle: 'Critical alerts via SMS',
                  provider: smsNotificationsProvider,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggle extends ConsumerWidget {
  final String title;
  final String subtitle;
  final StateProvider<bool> provider;

  const _NotificationToggle({
    required this.title,
    required this.subtitle,
    required this.provider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnabled = ref.watch(provider);

    return SwitchListTile(
      title: Text(title, style: AppTextStyles.bodyMedium),
      subtitle: Text(subtitle, style: AppTextStyles.caption),
      value: isEnabled,
      activeColor: AppColors.primary,
      onChanged: (value) {
        ref.read(provider.notifier).state = value;
      },
    );
  }
}

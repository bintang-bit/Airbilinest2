import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../bilinorm/presentation/screens/bilinorm_input_screen.dart';
import '../../../settings/presentation/screens/profile_screen.dart';
import '../../domain/entities/patient.dart';
import '../providers/navigation_provider.dart';
import '../providers/patient_provider.dart';
import 'patient_detail_screen.dart';

/// Dashboard screen following PRD-003 layout
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final patientsAsync = ref.watch(patientsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Text(tr(ref, 'appName')),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              _showNotificationsDialog(context, ref);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                  style: AppTextStyles.button.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context, ref, user),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(patientsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick actions
              _buildQuickActions(context, ref),
              const SizedBox(height: AppSpacing.lg),

              // Today's summary
              _buildTodaySummary(context, ref, patientsAsync),
              const SizedBox(height: AppSpacing.lg),

              // Recent patients
              _buildRecentPatients(context, ref, patientsAsync),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref, user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                    style: AppTextStyles.h2.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  user?.displayNameWithRole ?? 'User',
                  style: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
                ),
                Text(
                  user?.email ?? '',
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: Text(tr(ref, 'dashboard')),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.child_care),
            title: Text(tr(ref, 'patients')),
            onTap: () {
              Navigator.pop(context);
              ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.patients;
            },
          ),
          ListTile(
            leading: const Icon(Icons.devices),
            title: Text(tr(ref, 'devices')),
            onTap: () {
              Navigator.pop(context);
              ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.devices;
            },
          ),
          ListTile(
            leading: const Icon(Icons.calculate),
            title: Text(tr(ref, 'newBilinorm')),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BiliNormInputScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(tr(ref, 'settings')),
            onTap: () {
              Navigator.pop(context);
              ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.settings;
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text(tr(ref, 'logout'), style: const TextStyle(color: AppColors.error)),
            onTap: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr(ref, 'notifications'), style: AppTextStyles.h3),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(tr(ref, 'close')),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _NotificationItem(
                    icon: Icons.warning_amber,
                    iconColor: AppColors.error,
                    title: tr(ref, 'highTsbAlert'),
                    subtitle: 'Baby Ahmad - TSB 18.5 mg/dL',
                    time: '5 min ago',
                  ),
                  _NotificationItem(
                    icon: Icons.wb_sunny,
                    iconColor: AppColors.secondary,
                    title: tr(ref, 'phototherapyComplete'),
                    subtitle: 'Baby Siti - Session ended',
                    time: '1 hour ago',
                  ),
                  _NotificationItem(
                    icon: Icons.devices,
                    iconColor: AppColors.info,
                    title: tr(ref, 'deviceConnected'),
                    subtitle: 'BiliNest-001 is now online',
                    time: '2 hours ago',
                  ),
                  _NotificationItem(
                    icon: Icons.check_circle,
                    iconColor: AppColors.success,
                    title: tr(ref, 'tsbUpdated'),
                    subtitle: 'Baby Budi - 9.2 mg/dL (Normal)',
                    time: 'Yesterday',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'quickActions'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.calculate,
                    label: tr(ref, 'newBilinorm'),
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BiliNormInputScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.person_add,
                    label: tr(ref, 'addPatient'),
                    color: AppColors.success,
                    onTap: () {
                      ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.patients;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(tr(ref, 'addPatientFormComingSoon'))),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.devices,
                    label: tr(ref, 'monitorDevices'),
                    color: AppColors.info,
                    onTap: () {
                      ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.devices;
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.chat,
                    label: tr(ref, 'consultations'),
                    color: AppColors.warning,
                    onTap: () {
                      ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.chat;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySummary(BuildContext context, WidgetRef ref, AsyncValue<List<Patient>> patientsAsync) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(ref, 'todaysSummary'), style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            patientsAsync.when(
              data: (patients) {
                final activeCount = patients.where((p) => p.status == PatientStatus.active).length;
                final underPTCount = patients.where((p) => p.status == PatientStatus.underPhototherapy).length;
                final highTsbCount = patients.where((p) => (p.latestTsb ?? 0) > 15).length;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            value: activeCount.toString(),
                            label: tr(ref, 'activePatients'),
                            color: AppColors.primary,
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            value: underPTCount.toString(),
                            label: tr(ref, 'underPhototherapy'),
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            value: highTsbCount.toString(),
                            label: tr(ref, 'highTsbAlerts'),
                            color: AppColors.error,
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            value: '24',
                            label: tr(ref, 'devicesOnline'),
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error loading summary'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentPatients(BuildContext context, WidgetRef ref, AsyncValue<List<Patient>> patientsAsync) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(tr(ref, 'recentPatients'), style: AppTextStyles.h4),
            TextButton(
              onPressed: () {
                ref.read(mainTabIndexProvider.notifier).state = MainTabIndex.patients;
              },
              child: Text(tr(ref, 'viewAll')),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        patientsAsync.when(
          data: (patients) {
            if (patients.isEmpty) {
              return const NoPatientsWidget();
            }
            return Column(
              children: patients
                  .take(5)
                  .map(
                    (patient) => PatientCard(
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
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: LoadingIndicator(),
            ),
          ),
          error: (error, _) => AppErrorWidget(
            message: error.toString(),
            onRetry: () => ref.invalidate(patientsProvider),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppBorderRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.dataValueLarge.copyWith(color: color),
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

class _NotificationItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const _NotificationItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: AppTextStyles.bodyMedium),
        subtitle: Text(subtitle, style: AppTextStyles.caption),
        trailing: Text(time, style: AppTextStyles.caption),
      ),
    );
  }
}

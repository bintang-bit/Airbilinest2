import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../providers/navigation_provider.dart';
import 'dashboard_screen.dart';
import 'patient_list_screen.dart';
import '../../../device/presentation/screens/device_list_screen.dart';
import '../../../telemedicine/presentation/screens/consultation_list_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

/// Main shell with bottom navigation
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static final List<Widget> _screens = const [
    DashboardScreen(),
    PatientListScreen(),
    DeviceListScreen(),
    ConsultationListScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(mainTabIndexProvider);

    // Translated navigation labels
    final navLabels = [
      tr(ref, 'home'),
      tr(ref, 'patients'),
      tr(ref, 'devices'),
      tr(ref, 'chat'),
      tr(ref, 'settings'),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          ref.read(mainTabIndexProvider.notifier).state = index;
        },
        chatUnreadCount: 3, // Demo value
        labels: navLabels,
      ),
    );
  }
}

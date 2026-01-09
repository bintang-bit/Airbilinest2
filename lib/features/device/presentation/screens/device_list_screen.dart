import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/device.dart';
import '../providers/device_provider.dart';
import 'device_monitor_screen.dart';

/// Device list screen following PRD-003 layout
class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);
    final filteredDevices = ref.watch(filteredDevicesProvider);
    final summary = ref.watch(deviceSummaryProvider);
    final currentFilter = ref.watch(deviceFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'devices')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(devicesProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary bar
          if (summary.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: AppColors.surface,
              child: Text(
                Formatters.formatDeviceSummary(
                  summary['online'] ?? 0,
                  summary['offline'] ?? 0,
                  summary['idle'] ?? 0,
                ),
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Filter tabs
          Container(
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: _FilterTab(
                    label: 'All',
                    isSelected: currentFilter == 'all',
                    onTap: () {
                      ref.read(deviceFilterProvider.notifier).state = 'all';
                    },
                  ),
                ),
                Expanded(
                  child: _FilterTab(
                    label: 'Online',
                    isSelected: currentFilter == 'online',
                    onTap: () {
                      ref.read(deviceFilterProvider.notifier).state = 'online';
                    },
                  ),
                ),
                Expanded(
                  child: _FilterTab(
                    label: 'Active',
                    isSelected: currentFilter == 'active',
                    onTap: () {
                      ref.read(deviceFilterProvider.notifier).state = 'active';
                    },
                  ),
                ),
                Expanded(
                  child: _FilterTab(
                    label: 'Offline',
                    isSelected: currentFilter == 'offline',
                    onTap: () {
                      ref.read(deviceFilterProvider.notifier).state = 'offline';
                    },
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Device list
          Expanded(
            child: devicesAsync.when(
              data: (devices) {
                if (filteredDevices.isEmpty) {
                  return const NoDevicesWidget();
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(devicesProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: filteredDevices.length,
                    itemBuilder: (context, index) {
                      final device = filteredDevices[index];
                      return _DeviceCard(
                        device: device,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  DeviceMonitorScreen(deviceId: device.id),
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
                  ref.invalidate(devicesProvider);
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
          style: AppTextStyles.caption.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback? onTap;

  const _DeviceCard({
    required this.device,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Device icon with status
              _buildIcon(),
              const SizedBox(width: AppSpacing.md),

              // Device info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name, style: AppTextStyles.h4),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${device.model} • ${device.serialNumber}',
                      style: AppTextStyles.caption,
                    ),
                    if (device.currentPatientName != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.child_care, size: 14, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            device.currentPatientName!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (device.bedNumber != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.bed, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(device.bedNumber!, style: AppTextStyles.caption),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Status badge
              _buildStatusBadge(),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.devices,
            size: 28,
            color: _getStatusColor(),
          ),
          if (device.status == DeviceStatus.active)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  size: 8,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.round),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _getStatusColor(),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            device.statusDisplayName,
            style: AppTextStyles.caption.copyWith(
              color: _getStatusColor(),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (device.status) {
      case DeviceStatus.online:
        return AppColors.normal;
      case DeviceStatus.active:
        return AppColors.secondary;
      case DeviceStatus.idle:
        return AppColors.info;
      case DeviceStatus.offline:
        return AppColors.textSecondary;
      case DeviceStatus.maintenance:
        return AppColors.warning;
      case DeviceStatus.error:
        return AppColors.error;
    }
  }
}

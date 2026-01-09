import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/device.dart';
import '../providers/device_provider.dart';
import '../widgets/intensity_gauge.dart';

/// Device monitor screen with real-time telemetry
class DeviceMonitorScreen extends ConsumerWidget {
  final String deviceId;

  const DeviceMonitorScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceAsync = ref.watch(deviceByIdProvider(deviceId));
    final telemetryAsync = ref.watch(deviceTelemetryProvider(deviceId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr(ref, 'deviceMonitor')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Device settings
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              // TODO: Session history
            },
          ),
        ],
      ),
      body: deviceAsync.when(
        data: (device) {
          if (device == null) {
            return const AppErrorWidget(
              title: 'Device Not Found',
              message: 'The requested device could not be found.',
            );
          }
          return _buildContent(context, ref, device, telemetryAsync);
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => AppErrorWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(deviceByIdProvider(deviceId));
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    Device device,
    AsyncValue<DeviceTelemetry> telemetryAsync,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Device info card
          _DeviceInfoCard(device: device),
          const SizedBox(height: AppSpacing.md),

          // Telemetry data
          telemetryAsync.when(
            data: (telemetry) => _buildTelemetrySection(context, ref, telemetry),
            loading: () => Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: LoadingIndicator(message: tr(ref, 'connecting')),
              ),
            ),
            error: (error, stack) => const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppErrorWidget(
                  title: 'Connection Lost',
                  message: 'Unable to receive telemetry data.',
                  icon: Icons.wifi_off,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetrySection(BuildContext context, WidgetRef ref, DeviceTelemetry telemetry) {
    return Column(
      children: [
        // Intensity and Temperature gauges
        Row(
          children: [
            Expanded(
              child: _GaugeCard(
                title: tr(ref, 'irradiance'),
                child: IntensityGauge(
                  value: telemetry.intensity,
                  target: telemetry.targetIntensity,
                  min: 20,
                  max: 50,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _TelemetryCard(
                title: tr(ref, 'temperature'),
                value: Formatters.formatTemperature(telemetry.temperature),
                icon: Icons.thermostat,
                color: telemetry.isHighTemperature
                    ? AppColors.warning
                    : AppColors.normal,
                subtitle: telemetry.isHighTemperature ? 'Above normal' : 'Normal',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Session progress
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(ref, 'sessionDuration'), style: AppTextStyles.h4),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Elapsed', style: AppTextStyles.caption),
                        Text(
                          AppDateUtils.formatDuration(telemetry.sessionDuration),
                          style: AppTextStyles.dataValue,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Target', style: AppTextStyles.caption),
                        Text(
                          AppDateUtils.formatDuration(telemetry.targetDuration),
                          style: AppTextStyles.dataValue.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  child: LinearProgressIndicator(
                    value: telemetry.sessionProgress,
                    backgroundColor: AppColors.divider,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: Text(
                    Formatters.formatProgress(telemetry.sessionProgress),
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Control buttons
        if (telemetry.sessionStatus == SessionStatus.active)
          _buildControlButtons(context),
      ],
    );
  }

  Widget _buildControlButtons(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Controls', style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'Adjust Intensity',
                    icon: Icons.tune,
                    variant: ButtonVariant.outline,
                    onPressed: () {
                      // TODO: Show intensity dialog
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: CustomButton(
                    label: 'Pause',
                    icon: Icons.pause,
                    variant: ButtonVariant.outline,
                    onPressed: () {
                      // TODO: Show pause dialog
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CustomButton(
              label: 'Stop Session',
              icon: Icons.stop,
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
              isFullWidth: true,
              onPressed: () {
                // TODO: Show stop dialog
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            DangerButton(
              label: 'Emergency Stop',
              icon: Icons.emergency,
              isFullWidth: true,
              onPressed: () {
                // TODO: Show emergency stop dialog
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceInfoCard extends StatelessWidget {
  final Device device;

  const _DeviceInfoCard({required this.device});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
              ),
              child: const Icon(
                Icons.devices,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.name, style: AppTextStyles.h4),
                  Text(
                    '${device.model} • ${device.serialNumber}',
                    style: AppTextStyles.caption,
                  ),
                  if (device.currentPatientName != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.child_care, size: 16, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Text(
                          device.currentPatientName!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Connection indicator
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.normal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi,
                color: AppColors.normal,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugeCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _GaugeCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(title, style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _TelemetryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(title, style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.md),
            Icon(icon, size: 40, color: color),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: AppTextStyles.dataValue.copyWith(color: color),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: AppTextStyles.caption.copyWith(color: color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

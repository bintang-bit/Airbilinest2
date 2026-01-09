import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/formatters.dart';

/// Intensity gauge widget for device monitoring
class IntensityGauge extends StatelessWidget {
  final double value;
  final double target;
  final double min;
  final double max;
  final double size;

  const IntensityGauge({
    super.key,
    required this.value,
    required this.target,
    this.min = 20,
    this.max = 50,
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          value: value,
          target: target,
          min: min,
          max: max,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.toStringAsFixed(1),
                style: AppTextStyles.dataValueLarge.copyWith(
                  color: _getValueColor(),
                ),
              ),
              Text(
                'μW/cm²',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getValueColor() {
    if (value < 25) return AppColors.warning;
    if (value > 45) return AppColors.warning;
    return AppColors.normal;
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final double target;
  final double min;
  final double max;

  _GaugePainter({
    required this.value,
    required this.target,
    required this.min,
    required this.max,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    final strokeWidth = 12.0;

    // Background arc
    final backgroundPaint = Paint()
      ..color = AppColors.divider
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = 0.75 * math.pi;
    const sweepAngle = 1.5 * math.pi;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      backgroundPaint,
    );

    // Value arc
    final normalizedValue = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final valueSweepAngle = sweepAngle * normalizedValue;

    final valuePaint = Paint()
      ..color = _getGradientColor(normalizedValue)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      valueSweepAngle,
      false,
      valuePaint,
    );

    // Target marker
    final normalizedTarget = ((target - min) / (max - min)).clamp(0.0, 1.0);
    final targetAngle = startAngle + sweepAngle * normalizedTarget;
    final markerRadius = radius + 8;

    final markerCenter = Offset(
      center.dx + markerRadius * math.cos(targetAngle),
      center.dy + markerRadius * math.sin(targetAngle),
    );

    final markerPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    canvas.drawCircle(markerCenter, 4, markerPaint);
  }

  Color _getGradientColor(double normalized) {
    if (normalized < 0.2) return AppColors.warning; // Below 25
    if (normalized > 0.85) return AppColors.warning; // Above 45
    return AppColors.normal;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Simple temperature indicator
class TemperatureIndicator extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final double criticalThreshold;

  const TemperatureIndicator({
    super.key,
    required this.value,
    this.min = 35,
    this.max = 40,
    this.criticalThreshold = 39,
  });

  @override
  Widget build(BuildContext context) {
    final isCritical = value >= criticalThreshold;
    final color = isCritical ? AppColors.error : AppColors.normal;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.thermostat,
          size: 48,
          color: color,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          Formatters.formatTemperature(value),
          style: AppTextStyles.dataValue.copyWith(color: color),
        ),
        Text(
          isCritical ? 'HIGH' : 'Normal',
          style: AppTextStyles.caption.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Session timer display
class SessionTimer extends StatelessWidget {
  final Duration elapsed;
  final Duration target;

  const SessionTimer({
    super.key,
    required this.elapsed,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target.inSeconds > 0
        ? (elapsed.inSeconds / target.inSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatDuration(elapsed),
          style: AppTextStyles.dataValueLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'of ${_formatDuration(target)}',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.sm),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.divider,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

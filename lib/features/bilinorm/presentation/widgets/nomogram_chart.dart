import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../domain/entities/bilinorm.dart';

/// Simplified nomogram chart visualization
/// In production, this would use fl_chart for interactive line charts
class NomogramChart extends StatelessWidget {
  final BiliNormResult result;

  const NomogramChart({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: CustomPaint(
        size: Size.infinite,
        painter: _NomogramPainter(result: result),
      ),
    );
  }
}

class _NomogramPainter extends CustomPainter {
  final BiliNormResult result;

  _NomogramPainter({required this.result});

  @override
  void paint(Canvas canvas, Size size) {
    final paddingLeft = 40.0;
    final paddingBottom = 30.0;
    final paddingTop = 20.0;
    final paddingRight = 20.0;

    final chartWidth = size.width - paddingLeft - paddingRight;
    final chartHeight = size.height - paddingTop - paddingBottom;

    // Draw axis
    final axisPaint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;

    // Y-axis
    canvas.drawLine(
      Offset(paddingLeft, paddingTop),
      Offset(paddingLeft, size.height - paddingBottom),
      axisPaint,
    );

    // X-axis
    canvas.drawLine(
      Offset(paddingLeft, size.height - paddingBottom),
      Offset(size.width - paddingRight, size.height - paddingBottom),
      axisPaint,
    );

    // Draw grid lines
    final gridPaint = Paint()
      ..color = AppColors.divider.withOpacity(0.3)
      ..strokeWidth = 1;

    // Y-axis labels and grid (TSB 0-25)
    for (int i = 0; i <= 5; i++) {
      final y = paddingTop + chartHeight * (1 - i / 5);
      canvas.drawLine(
        Offset(paddingLeft, y),
        Offset(size.width - paddingRight, y),
        gridPaint,
      );

      final text = TextPainter(
        text: TextSpan(
          text: (i * 5).toString(),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      text.layout();
      text.paint(canvas, Offset(paddingLeft - text.width - 5, y - text.height / 2));
    }

    // X-axis labels (Hours 0-168)
    for (int i = 0; i <= 7; i++) {
      final x = paddingLeft + chartWidth * i / 7;
      final text = TextPainter(
        text: TextSpan(
          text: '${i * 24}h',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      text.layout();
      text.paint(canvas, Offset(x - text.width / 2, size.height - paddingBottom + 5));
    }

    // Helper to convert data point to canvas coordinates
    Offset toCanvas(ChartPoint point) {
      final x = paddingLeft + (point.x / 168) * chartWidth;
      final y = paddingTop + chartHeight * (1 - point.y / 25);
      return Offset(x, y);
    }

    // Draw safe zone (filled area)
    final safePath = Path();
    final safeZone = result.nomogramData.safeZone;
    if (safeZone.isNotEmpty) {
      safePath.moveTo(toCanvas(safeZone.first).dx, size.height - paddingBottom);
      for (final point in safeZone) {
        final pos = toCanvas(point);
        safePath.lineTo(pos.dx, pos.dy);
      }
      safePath.lineTo(toCanvas(safeZone.last).dx, size.height - paddingBottom);
      safePath.close();

      final safePaint = Paint()
        ..color = AppColors.normal.withOpacity(0.2)
        ..style = PaintingStyle.fill;
      canvas.drawPath(safePath, safePaint);
    }

    // Draw PT threshold line
    final ptPaint = Paint()
      ..color = AppColors.warning
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final ptPath = Path();
    final ptLine = result.nomogramData.ptThresholdLine;
    if (ptLine.isNotEmpty) {
      ptPath.moveTo(toCanvas(ptLine.first).dx, toCanvas(ptLine.first).dy);
      for (final point in ptLine) {
        ptPath.lineTo(toCanvas(point).dx, toCanvas(point).dy);
      }
      canvas.drawPath(ptPath, ptPaint);
    }

    // Draw exchange threshold line
    final exchangePaint = Paint()
      ..color = AppColors.error
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final exchangePath = Path();
    final exchangeLine = result.nomogramData.exchangeThresholdLine;
    if (exchangeLine.isNotEmpty) {
      exchangePath.moveTo(toCanvas(exchangeLine.first).dx, toCanvas(exchangeLine.first).dy);
      for (final point in exchangeLine) {
        exchangePath.lineTo(toCanvas(point).dx, toCanvas(point).dy);
      }
      canvas.drawPath(exchangePath, exchangePaint);
    }

    // Draw patient point
    final patientPoint = toCanvas(result.nomogramData.patientPoint);
    
    // White circle background
    final bgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(patientPoint, 10, bgPaint);

    // Colored circle
    final pointPaint = Paint()
      ..color = _getPatientPointColor()
      ..style = PaintingStyle.fill;
    canvas.drawCircle(patientPoint, 8, pointPaint);

    // White border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(patientPoint, 8, borderPaint);

    // Draw legend
    _drawLegend(canvas, size);
  }

  Color _getPatientPointColor() {
    switch (result.recommendation) {
      case TreatmentRecommendation.noTreatment:
      case TreatmentRecommendation.observe:
        return AppColors.normal;
      case TreatmentRecommendation.startPt:
        return AppColors.warning;
      case TreatmentRecommendation.intensivePt:
      case TreatmentRecommendation.considerExchange:
        return AppColors.error;
    }
  }

  void _drawLegend(Canvas canvas, Size size) {
    final items = [
      ('Safe Zone', AppColors.normal),
      ('PT Threshold', AppColors.warning),
      ('Exchange', AppColors.error),
      ('Patient', AppColors.primary),
    ];

    var x = 50.0;
    for (final (label, color) in items) {
      // Draw color indicator
      final indicatorPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, 10), 5, indicatorPaint);

      // Draw label
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      text.layout();
      text.paint(canvas, Offset(x + 10, 10 - text.height / 2));

      x += text.width + 30;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

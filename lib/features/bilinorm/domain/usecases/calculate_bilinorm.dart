import '../entities/bilinorm.dart';

/// BiliNorm calculation algorithm based on Indonesian National Guidelines
/// as specified in PRD-003
class CalculateBiliNorm {
  /// Execute BiliNorm calculation
  BiliNormResult call(BiliNormInput input) {
    // 1. Calculate treatment thresholds
    final thresholds = _calculateThresholds(input);

    // 2. Determine recommendation
    final recommendation = _getRecommendation(
      input.tsbLevel,
      thresholds.ptThreshold,
      thresholds.exchangeThreshold,
    );

    // 3. Generate nomogram data
    final nomogramData = _generateNomogramData(input, thresholds);

    // 4. Create recommended actions
    final actions = _getRecommendedActions(recommendation, input);

    return BiliNormResult(
      input: input,
      recommendation: recommendation,
      ptThreshold: thresholds.ptThreshold,
      exchangeThreshold: thresholds.exchangeThreshold,
      bindMScore: 0, // To be assessed separately
      abeRisk: _calculateAbeRisk(input.tsbLevel, thresholds),
      ksdRisk: _calculateKsdRisk(input),
      recommendedActions: actions,
      nomogramData: nomogramData,
      calculatedAt: DateTime.now(),
    );
  }

  _ThresholdValues _calculateThresholds(BiliNormInput input) {
    if (input.gestationalAgeWeeks >= 35) {
      return _getTermThresholds(input);
    } else {
      return _getPretermThresholds(input);
    }
  }

  _ThresholdValues _getTermThresholds(BiliNormInput input) {
    final ageHours = input.postnatalAgeHours;
    double ptThreshold;
    double exchangeThreshold;

    // Based on PRD-003 term baby thresholds
    if (ageHours < 24) {
      ptThreshold = 9.0; // 8-10 range, use middle
      exchangeThreshold = 14.0; // 13-15 range
    } else if (ageHours < 48) {
      ptThreshold = 13.0; // 12-14 range
      exchangeThreshold = 18.0; // 17-19 range
    } else if (ageHours < 72) {
      ptThreshold = 15.0; // 14-16 range
      exchangeThreshold = 20.0; // 19-21 range
    } else {
      ptThreshold = 16.0; // 15-17 range
      exchangeThreshold = 21.0; // 20-22 range
    }

    // Apply risk factor adjustment (-2 if any risk factors)
    if (input.hasRiskFactors) {
      ptThreshold -= 2.0;
      exchangeThreshold -= 2.0;
    }

    return _ThresholdValues(ptThreshold, exchangeThreshold);
  }

  _ThresholdValues _getPretermThresholds(BiliNormInput input) {
    final weightGrams = input.birthWeightGrams;
    double ptThreshold;
    double offsetForExchange;

    // Based on PRD-003 preterm thresholds by weight
    if (weightGrams < 1000) {
      // ELBW
      ptThreshold = 6.0; // 5-7 range
      offsetForExchange = 3.0;
    } else if (weightGrams < 1500) {
      // VLBW
      ptThreshold = 8.0; // 7-9 range
      offsetForExchange = 4.0;
    } else if (weightGrams < 2000) {
      // LBW
      ptThreshold = 10.0; // 9-11 range
      offsetForExchange = 5.0;
    } else {
      ptThreshold = 11.0; // 10-12 range
      offsetForExchange = 5.0;
    }

    final exchangeThreshold = ptThreshold + offsetForExchange;

    // Apply risk factor adjustment
    if (input.hasRiskFactors) {
      return _ThresholdValues(ptThreshold - 2.0, exchangeThreshold - 2.0);
    }

    return _ThresholdValues(ptThreshold, exchangeThreshold);
  }

  TreatmentRecommendation _getRecommendation(
    double tsbLevel,
    double ptThreshold,
    double exchangeThreshold,
  ) {
    if (tsbLevel >= exchangeThreshold) {
      return TreatmentRecommendation.considerExchange;
    }
    if (tsbLevel >= ptThreshold + 3) {
      return TreatmentRecommendation.intensivePt;
    }
    if (tsbLevel >= ptThreshold) {
      return TreatmentRecommendation.startPt;
    }
    if (tsbLevel >= ptThreshold - 2) {
      return TreatmentRecommendation.observe;
    }
    return TreatmentRecommendation.noTreatment;
  }

  NomogramData _generateNomogramData(
    BiliNormInput input,
    _ThresholdValues thresholds,
  ) {
    // Generate threshold lines over 168 hours (7 days)
    final safeZone = <ChartPoint>[];
    final ptLine = <ChartPoint>[];
    final exchangeLine = <ChartPoint>[];

    for (int hours = 0; hours <= 168; hours += 6) {
      // Simplified linear interpolation for demo
      final pt = _interpolateThreshold(hours, thresholds.ptThreshold, input.isTerm);
      final exchange = _interpolateThreshold(hours, thresholds.exchangeThreshold, input.isTerm);

      safeZone.add(ChartPoint(hours.toDouble(), pt - 2));
      ptLine.add(ChartPoint(hours.toDouble(), pt));
      exchangeLine.add(ChartPoint(hours.toDouble(), exchange));
    }

    final patientPoint = ChartPoint(
      input.postnatalAgeHours.toDouble(),
      input.tsbLevel,
    );

    return NomogramData(
      safeZone: safeZone,
      ptThresholdLine: ptLine,
      exchangeThresholdLine: exchangeLine,
      patientPoint: patientPoint,
    );
  }

  double _interpolateThreshold(int hours, double baseThreshold, bool isTerm) {
    // Simplified threshold curve
    if (hours < 24) {
      return baseThreshold * 0.6;
    } else if (hours < 48) {
      return baseThreshold * 0.8;
    } else if (hours < 72) {
      return baseThreshold * 0.95;
    } else {
      return baseThreshold;
    }
  }

  List<String> _getRecommendedActions(
    TreatmentRecommendation recommendation,
    BiliNormInput input,
  ) {
    switch (recommendation) {
      case TreatmentRecommendation.noTreatment:
        return [
          'Continue routine monitoring',
          'Repeat TSB in 24 hours if needed',
        ];
      case TreatmentRecommendation.observe:
        return [
          'Close clinical observation',
          'Repeat TSB in 6-12 hours',
          'Monitor for signs of ABE',
        ];
      case TreatmentRecommendation.startPt:
        return [
          'Start conventional phototherapy',
          'Repeat TSB in 4-6 hours',
          'Ensure adequate hydration',
          'Monitor for ABE signs',
        ];
      case TreatmentRecommendation.intensivePt:
        return [
          'Start intensive phototherapy immediately',
          'Repeat TSB in 2-4 hours',
          'Maximize BSA exposure',
          'Consider IV fluids',
          'Prepare for possible exchange',
          'Monitor closely for ABE',
        ];
      case TreatmentRecommendation.considerExchange:
        return [
          'URGENT: Consider exchange transfusion',
          'Continue intensive phototherapy',
          'Obtain blood typing and crossmatch',
          'Consult neonatology immediately',
          'Monitor for acute ABE signs',
          'Prepare NICU for procedure',
        ];
    }
  }

  String _calculateAbeRisk(double tsbLevel, _ThresholdValues thresholds) {
    if (tsbLevel >= thresholds.exchangeThreshold) {
      return 'High';
    }
    if (tsbLevel >= thresholds.ptThreshold + 3) {
      return 'Moderate';
    }
    if (tsbLevel >= thresholds.ptThreshold) {
      return 'Low';
    }
    return 'Minimal';
  }

  String? _calculateKsdRisk(BiliNormInput input) {
    // Kernicterus Spectrum Disorder risk
    if (input.tsbLevel > 25) {
      return 'High risk of KSD';
    }
    if (input.hasRiskFactors && input.tsbLevel > 20) {
      return 'Elevated KSD risk';
    }
    return null;
  }
}

class _ThresholdValues {
  final double ptThreshold;
  final double exchangeThreshold;

  _ThresholdValues(this.ptThreshold, this.exchangeThreshold);
}

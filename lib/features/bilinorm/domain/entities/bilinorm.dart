import 'package:equatable/equatable.dart';

/// Treatment recommendation enum based on PRD
enum TreatmentRecommendation {
  noTreatment,
  observe,
  startPt,
  intensivePt,
  considerExchange,
}

/// BiliNorm input data
class BiliNormInput extends Equatable {
  final double tsbLevel; // mg/dL
  final DateTime measurementTime;
  final DateTime dateOfBirth;
  final int gestationalAgeWeeks;
  final int? gestationalAgeDays;
  final int birthWeightGrams;
  final List<String> riskFactors;
  final double? albuminLevel; // g/L

  const BiliNormInput({
    required this.tsbLevel,
    required this.measurementTime,
    required this.dateOfBirth,
    required this.gestationalAgeWeeks,
    this.gestationalAgeDays,
    required this.birthWeightGrams,
    this.riskFactors = const [],
    this.albuminLevel,
  });

  /// Calculate postnatal age in hours at measurement time
  int get postnatalAgeHours => measurementTime.difference(dateOfBirth).inHours;

  /// Check if patient has any risk factors
  bool get hasRiskFactors => riskFactors.isNotEmpty;

  /// Check if preterm
  bool get isPreterm => gestationalAgeWeeks < 37;

  /// Check if term
  bool get isTerm => gestationalAgeWeeks >= 37;

  /// Check if near-term (35-36 weeks)
  bool get isNearTerm =>
      gestationalAgeWeeks >= 35 && gestationalAgeWeeks < 37;

  @override
  List<Object?> get props => [
        tsbLevel,
        measurementTime,
        dateOfBirth,
        gestationalAgeWeeks,
        birthWeightGrams,
        riskFactors,
      ];
}

/// BiliNorm calculation result
class BiliNormResult extends Equatable {
  final BiliNormInput input;
  final TreatmentRecommendation recommendation;
  final double ptThreshold;
  final double exchangeThreshold;
  final int bindMScore;
  final String abeRisk;
  final String? ksdRisk;
  final List<String> recommendedActions;
  final NomogramData nomogramData;
  final DateTime calculatedAt;

  const BiliNormResult({
    required this.input,
    required this.recommendation,
    required this.ptThreshold,
    required this.exchangeThreshold,
    required this.bindMScore,
    required this.abeRisk,
    this.ksdRisk,
    required this.recommendedActions,
    required this.nomogramData,
    required this.calculatedAt,
  });

  /// Get recommendation display name
  String get recommendationDisplayName {
    switch (recommendation) {
      case TreatmentRecommendation.noTreatment:
        return 'No Treatment Required';
      case TreatmentRecommendation.observe:
        return 'Close Observation';
      case TreatmentRecommendation.startPt:
        return 'Start Phototherapy';
      case TreatmentRecommendation.intensivePt:
        return 'Intensive Phototherapy';
      case TreatmentRecommendation.considerExchange:
        return 'Consider Exchange Transfusion';
    }
  }

  /// Check if urgent action needed
  bool get isUrgent =>
      recommendation == TreatmentRecommendation.intensivePt ||
      recommendation == TreatmentRecommendation.considerExchange;

  @override
  List<Object?> get props => [
        input,
        recommendation,
        ptThreshold,
        exchangeThreshold,
        bindMScore,
      ];
}

/// Data for nomogram chart visualization
class NomogramData {
  final List<ChartPoint> safeZone;
  final List<ChartPoint> ptThresholdLine;
  final List<ChartPoint> exchangeThresholdLine;
  final ChartPoint patientPoint;

  const NomogramData({
    required this.safeZone,
    required this.ptThresholdLine,
    required this.exchangeThresholdLine,
    required this.patientPoint,
  });
}

/// Point for chart visualization
class ChartPoint {
  final double x; // Hours
  final double y; // TSB level

  const ChartPoint(this.x, this.y);
}

/// BIND-M Assessment domains
class BindMAssessment {
  final int mentalStatus; // 0-2
  final int muscleTone; // 0-2
  final int cry; // 0-2
  final int gaze; // 0-2

  const BindMAssessment({
    this.mentalStatus = 0,
    this.muscleTone = 0,
    this.cry = 0,
    this.gaze = 0,
  });

  int get totalScore => mentalStatus + muscleTone + cry + gaze;

  String get riskLevel {
    if (totalScore == 0) return 'None';
    if (totalScore <= 4) return 'Mild';
    if (totalScore <= 6) return 'Moderate';
    return 'Severe';
  }
}

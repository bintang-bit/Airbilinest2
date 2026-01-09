/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'AirBilinest';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Neonatal Care Made Smarter';

  // Clinical Thresholds (BiliNorm)
  static const double minTsbMgDl = 0.0;
  static const double maxTsbMgDl = 30.0;
  static const double mgDlToUmolL = 17.1; // Conversion factor

  static const int minGestationalAgeWeeks = 24;
  static const int maxGestationalAgeWeeks = 44;

  static const int minBirthWeightGrams = 400;
  static const int maxBirthWeightGrams = 6000;

  static const double minAlbuminGL = 15.0;
  static const double maxAlbuminGL = 50.0;

  // Phototherapy Thresholds
  static const double minIntensityUwCm2 = 20.0;
  static const double maxIntensityUwCm2 = 50.0;
  static const double recommendedMinTermIntensity = 30.0;
  static const double recommendedMaxTermIntensity = 40.0;
  static const double recommendedMinPretermIntensity = 25.0;
  static const double recommendedMaxPretermIntensity = 35.0;
  static const double approvalThresholdIntensity = 45.0;

  static const Duration minSessionDuration = Duration(minutes: 30);
  static const Duration maxSessionDuration = Duration(hours: 24);
  static const Duration recommendedSessionDuration = Duration(hours: 6);
  static const Duration maxContinuousDuration = Duration(hours: 12);

  // Temperature Thresholds (Device)
  static const double minTemperatureCelsius = 35.0;
  static const double maxTemperatureCelsius = 39.0;
  static const double criticalTemperatureCelsius = 40.0;

  // Session Timeouts
  static const Duration sessionTimeout = Duration(hours: 8);
  static const Duration tokenRefreshInterval = Duration(minutes: 14);
  static const Duration mqttReconnectInterval = Duration(seconds: 5);
  static const Duration telemetryUpdateInterval = Duration(seconds: 10);

  // UI Constants
  static const int maxRecentPatients = 5;
  static const int paginationLimit = 20;
  static const Duration debounceDelay = Duration(milliseconds: 300);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Chart Constants
  static const int maxChartDataPoints = 360; // 6 hours at 10s interval
  static const int nomogramHoursMin = 0;
  static const int nomogramHoursMax = 168; // 7 days

  // Validation
  static const int minPasswordLength = 8;
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
}

/// Clinical risk factors for BiliNorm calculation
class RiskFactors {
  RiskFactors._();

  static const String aboRhIncompatibility = 'abo_rh_incompatibility';
  static const String g6pdDeficiency = 'g6pd_deficiency';
  static const String hemolysis = 'hemolysis';
  static const String sepsis = 'sepsis';
  static const String asphyxia = 'asphyxia';
  static const String hypoalbuminemia = 'hypoalbuminemia';

  static const List<String> all = [
    aboRhIncompatibility,
    g6pdDeficiency,
    hemolysis,
    sepsis,
    asphyxia,
    hypoalbuminemia,
  ];

  static String getDisplayName(String factor) {
    switch (factor) {
      case aboRhIncompatibility:
        return 'ABO/Rh Incompatibility';
      case g6pdDeficiency:
        return 'G6PD Deficiency';
      case hemolysis:
        return 'Hemolysis';
      case sepsis:
        return 'Sepsis/Infection';
      case asphyxia:
        return 'Asphyxia';
      case hypoalbuminemia:
        return 'Hypoalbuminemia';
      default:
        return factor;
    }
  }
}

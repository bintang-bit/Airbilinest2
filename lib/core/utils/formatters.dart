import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Number and clinical data formatting utilities
class Formatters {
  Formatters._();

  static final NumberFormat _decimalFormat = NumberFormat('#,##0.0');
  static final NumberFormat _integerFormat = NumberFormat('#,##0');
  static final NumberFormat _percentFormat = NumberFormat('#,##0.0%');

  /// Format TSB level as "14.2 mg/dL"
  static String formatTsb(double value, {bool includeUnit = true}) {
    final formatted = _decimalFormat.format(value);
    return includeUnit ? '$formatted mg/dL' : formatted;
  }

  /// Format TSB level in μmol/L
  static String formatTsbUmol(double mgDlValue, {bool includeUnit = true}) {
    final umolValue = mgDlValue * AppConstants.mgDlToUmolL;
    final formatted = _decimalFormat.format(umolValue);
    return includeUnit ? '$formatted μmol/L' : formatted;
  }

  /// Convert mg/dL to μmol/L
  static double mgDlToUmolL(double mgDl) => mgDl * AppConstants.mgDlToUmolL;

  /// Convert μmol/L to mg/dL
  static double umolLToMgDl(double umol) => umol / AppConstants.mgDlToUmolL;

  /// Format intensity as "32.5 μW/cm²"
  static String formatIntensity(double value, {bool includeUnit = true}) {
    final formatted = _decimalFormat.format(value);
    return includeUnit ? '$formatted μW/cm²' : formatted;
  }

  /// Format temperature as "37.8°C"
  static String formatTemperature(double value) {
    return '${_decimalFormat.format(value)}°C';
  }

  /// Format weight in grams
  static String formatWeight(int grams, {bool includeUnit = true}) {
    final formatted = _integerFormat.format(grams);
    return includeUnit ? '${formatted}g' : formatted;
  }

  /// Format percentage as "85.5%"
  static String formatPercentage(double value) {
    return _percentFormat.format(value / 100);
  }

  /// Format progress percentage (0-1) as "85%"
  static String formatProgress(double value) {
    return '${(value * 100).toInt()}%';
  }

  /// Format gestational age as "38w" or "35+3"
  static String formatGestationalAge(int weeks, {int? days}) {
    if (days != null && days > 0) {
      return '$weeks+$days';
    }
    return '${weeks}w';
  }

  /// Format MRN with prefix
  static String formatMrn(String mrn) {
    if (!mrn.toUpperCase().startsWith('MRN')) {
      return 'MRN: $mrn';
    }
    return mrn;
  }

  /// Format light dose as "1,208 J/cm²"
  static String formatLightDose(double joulesPerCm2) {
    return '${_integerFormat.format(joulesPerCm2)} J/cm²';
  }

  /// Format reduction as "-2.4 mg/dL (-16.9%)"
  static String formatTsbReduction(double reduction, double percentage) {
    final sign = reduction >= 0 ? '-' : '+';
    return '$sign${_decimalFormat.format(reduction.abs())} mg/dL (${formatPercentage(percentage.abs())})';
  }

  /// Format alert count with plural
  static String formatAlertCount(int count) {
    if (count == 0) return 'No alerts';
    if (count == 1) return '1 alert';
    return '$count alerts';
  }

  /// Format device count summary
  static String formatDeviceSummary(int online, int offline, int idle) {
    return '$online Online  •  $offline Offline  •  $idle Idle';
  }
}

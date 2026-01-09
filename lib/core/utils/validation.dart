import '../constants/app_constants.dart';

/// Validation utility functions
class ValidationUtils {
  ValidationUtils._();

  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final regex = RegExp(AppConstants.emailRegex);
    if (!regex.hasMatch(value)) {
      return 'Invalid email format';
    }
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate TSB level
  static String? validateTsb(double? value) {
    if (value == null) {
      return 'TSB level is required';
    }
    if (value < AppConstants.minTsbMgDl || value > AppConstants.maxTsbMgDl) {
      return 'TSB must be between ${AppConstants.minTsbMgDl} and ${AppConstants.maxTsbMgDl} mg/dL';
    }
    return null;
  }

  /// Validate gestational age in weeks
  static String? validateGestationalAge(int? value) {
    if (value == null) {
      return 'Gestational age is required';
    }
    if (value < AppConstants.minGestationalAgeWeeks ||
        value > AppConstants.maxGestationalAgeWeeks) {
      return 'Gestational age must be between ${AppConstants.minGestationalAgeWeeks} and ${AppConstants.maxGestationalAgeWeeks} weeks';
    }
    return null;
  }

  /// Validate birth weight in grams
  static String? validateBirthWeight(int? value) {
    if (value == null) {
      return 'Birth weight is required';
    }
    if (value < AppConstants.minBirthWeightGrams ||
        value > AppConstants.maxBirthWeightGrams) {
      return 'Birth weight must be between ${AppConstants.minBirthWeightGrams} and ${AppConstants.maxBirthWeightGrams} grams';
    }
    return null;
  }

  /// Validate albumin level (optional field)
  static String? validateAlbumin(double? value) {
    if (value == null) return null; // Optional field
    if (value < AppConstants.minAlbuminGL || value > AppConstants.maxAlbuminGL) {
      return 'Albumin must be between ${AppConstants.minAlbuminGL} and ${AppConstants.maxAlbuminGL} g/L';
    }
    return null;
  }

  /// Validate phototherapy intensity
  static String? validateIntensity(double? value) {
    if (value == null) {
      return 'Intensity is required';
    }
    if (value < AppConstants.minIntensityUwCm2 ||
        value > AppConstants.maxIntensityUwCm2) {
      return 'Intensity must be between ${AppConstants.minIntensityUwCm2} and ${AppConstants.maxIntensityUwCm2} μW/cm²';
    }
    return null;
  }

  /// Check if intensity requires approval
  static bool requiresApproval(double intensity) {
    return intensity > AppConstants.approvalThresholdIntensity;
  }

  /// Validate session duration
  static String? validateDuration(Duration? value) {
    if (value == null) {
      return 'Duration is required';
    }
    if (value < AppConstants.minSessionDuration) {
      return 'Duration must be at least 30 minutes';
    }
    if (value > AppConstants.maxSessionDuration) {
      return 'Duration cannot exceed 24 hours';
    }
    return null;
  }

  /// Validate MRN (Medical Record Number)
  static String? validateMrn(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Medical Record Number is required';
    }
    if (value.length < 3) {
      return 'Invalid Medical Record Number';
    }
    return null;
  }

  /// Validate patient name
  static String? validatePatientName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Patient name is required';
    }
    if (value.length < 2) {
      return 'Name is too short';
    }
    return null;
  }
}

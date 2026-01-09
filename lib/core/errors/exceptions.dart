/// Base exception class for app errors
class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message';
}

/// Server errors from API
class ServerException extends AppException {
  final int? statusCode;

  ServerException(super.message, {super.code, this.statusCode});
}

/// Network connection errors
class NetworkException extends AppException {
  NetworkException([String message = 'No internet connection']) : super(message);
}

/// Cache/local storage errors
class CacheException extends AppException {
  CacheException([String message = 'Cache error']) : super(message);
}

/// Authentication errors
class AuthException extends AppException {
  AuthException(super.message, {super.code});
}

/// Unauthorized access
class UnauthorizedException extends AuthException {
  UnauthorizedException([String message = 'Unauthorized']) : super(message);
}

/// Session expired
class SessionExpiredException extends AuthException {
  SessionExpiredException([String message = 'Session expired']) : super(message);
}

/// Validation errors
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  ValidationException(super.message, {this.fieldErrors});
}

/// Device/IoT errors
class DeviceException extends AppException {
  DeviceException(super.message, {super.code});
}

/// MQTT connection errors
class MqttException extends DeviceException {
  MqttException(super.message, {super.code});
}

/// Invalid intensity setting
class InvalidIntensityException extends DeviceException {
  InvalidIntensityException(super.message);
}

/// Invalid duration setting
class InvalidDurationException extends DeviceException {
  InvalidDurationException(super.message);
}

/// Approval required for high intensity
class ApprovalRequiredException extends DeviceException {
  ApprovalRequiredException(super.message);
}

/// Invalid device state for action
class InvalidStateException extends DeviceException {
  InvalidStateException(super.message);
}

/// Timeout waiting for device response
class TimeoutException extends DeviceException {
  TimeoutException([String message = 'Operation timed out']) : super(message);
}

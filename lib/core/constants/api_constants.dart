/// API constants for backend communication
class ApiConstants {
  ApiConstants._();

  // Base URLs
  static const String baseUrl = 'https://api.airbilinest.com/v1';
  static const String mqttBrokerUrl = 'mqtt.airbilinest.com';
  static const int mqttBrokerPort = 8883;

  // Endpoints - Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';

  // Endpoints - Patients
  static const String patients = '/patients';
  static const String patientDetail = '/patients/{id}';
  static const String patientSearch = '/patients/search';

  // Endpoints - BiliNorm
  static const String biliNormCalculate = '/bilinorm/calculate';
  static const String biliNormHistory = '/bilinorm/history';

  // Endpoints - Devices
  static const String devices = '/devices';
  static const String deviceDetail = '/devices/{id}';
  static const String deviceTelemetry = '/devices/{id}/telemetry';
  static const String deviceSessions = '/devices/{id}/sessions';

  // Endpoints - Phototherapy Sessions
  static const String sessions = '/sessions';
  static const String sessionStart = '/sessions/start';
  static const String sessionStop = '/sessions/{id}/stop';
  static const String sessionPause = '/sessions/{id}/pause';
  static const String sessionResume = '/sessions/{id}/resume';

  // Endpoints - Consultations
  static const String consultations = '/consultations';
  static const String consultationRequest = '/consultations/request';

  // MQTT Topics
  static const String mqttTelemetryTopic = 'devices/{hospital_id}/{device_id}/telemetry';
  static const String mqttCommandsTopic = 'devices/{hospital_id}/{device_id}/commands';
  static const String mqttResponsesTopic = 'devices/{hospital_id}/{device_id}/responses';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}

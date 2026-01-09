/// Route constants for navigation
class RouteConstants {
  RouteConstants._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  // Main Routes (Bottom Nav)
  static const String dashboard = '/dashboard';
  static const String patients = '/patients';
  static const String devices = '/devices';
  static const String consultations = '/consultations';
  static const String settings = '/settings';

  // Patient Routes
  static const String patientDetail = '/patients/:id';
  static const String patientForm = '/patients/form';
  static const String patientEdit = '/patients/:id/edit';

  // BiliNorm Routes
  static const String biliNormInput = '/bilinorm/input';
  static const String biliNormInputWithPatient = '/patients/:patientId/bilinorm';
  static const String biliNormResult = '/bilinorm/result';

  // Device Routes
  static const String deviceDetail = '/devices/:id';
  static const String deviceMonitor = '/devices/:id/monitor';
  static const String deviceSettings = '/devices/:id/settings';
  static const String sessionHistory = '/devices/:id/sessions';
  static const String sessionDetail = '/sessions/:id';

  // Telemedicine Routes
  static const String consultationDetail = '/consultations/:id';
  static const String videoCall = '/consultations/:id/call';

  // Settings Routes
  static const String profile = '/settings/profile';
  static const String preferences = '/settings/preferences';
  static const String about = '/settings/about';

  // Helper method to create path with parameters
  static String patientDetailPath(String id) => '/patients/$id';
  static String deviceDetailPath(String id) => '/devices/$id';
  static String deviceMonitorPath(String id) => '/devices/$id/monitor';
  static String biliNormWithPatientPath(String patientId) =>
      '/patients/$patientId/bilinorm';
  static String sessionDetailPath(String id) => '/sessions/$id';
  static String consultationDetailPath(String id) => '/consultations/$id';
  static String videoCallPath(String id) => '/consultations/$id/call';
}

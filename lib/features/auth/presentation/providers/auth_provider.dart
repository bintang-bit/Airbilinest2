import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/biometric_service.dart';
import '../../domain/entities/user.dart';

/// Authentication state
class AuthState {
  final User? user;
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: errorMessage,
    );
  }

  factory AuthState.initial() => const AuthState();

  factory AuthState.loading() => const AuthState(isLoading: true);

  factory AuthState.authenticated(User user) => AuthState(
        user: user,
        isAuthenticated: true,
      );

  factory AuthState.error(String message) => AuthState(
        errorMessage: message,
      );
}

/// Auth state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final BiometricService _biometricService;

  AuthNotifier(this._biometricService) : super(AuthState.initial());

  /// Check if user is already logged in (on app start)
  Future<void> checkAuthStatus() async {
    state = AuthState.loading();

    // Simulate checking stored token
    await Future.delayed(const Duration(seconds: 2));

    // For demo, create a mock user
    // In production, this would check secure storage for token
    // and validate with backend

    // Start as not authenticated for demo
    state = AuthState.initial();
  }

  /// Login with email and password
  Future<bool> login(String email, String password) async {
    state = AuthState.loading();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock validation
      if (email.isEmpty || password.isEmpty) {
        state = AuthState.error('Please enter email and password');
        return false;
      }

      // For demo, accept any email/password with basic validation
      if (!email.contains('@')) {
        state = AuthState.error('Invalid email format');
        return false;
      }

      if (password.length < 6) {
        state = AuthState.error('Password must be at least 6 characters');
        return false;
      }

      // Create mock user
      final user = User(
        id: 'user-001',
        email: email,
        fullName: _extractNameFromEmail(email),
        role: UserRole.attending,
        hospitalId: 'hospital-001',
        hospitalName: 'Dr. Soetomo Hospital',
        wardId: 'ward-nicu',
        wardName: 'NICU',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      state = AuthState.authenticated(user);
      return true;
    } catch (e) {
      state = AuthState.error('Login failed: ${e.toString()}');
      return false;
    }
  }

  /// Login with biometrics (REAL IMPLEMENTATION)
  Future<bool> loginWithBiometrics() async {
    state = AuthState.loading();

    try {
      // 1. Check if biometric is available
      final isAvailable = await _biometricService.isBiometricAvailable();
      if (!isAvailable) {
        state = AuthState.error(
          'Biometric not available. Please setup fingerprint/Face ID in your device settings, or use email login.',
        );
        return false;
      }

      // 2. Check if biometrics are enrolled
      final availableBiometrics = await _biometricService.getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        state = AuthState.error(
          'No biometrics enrolled. Please add fingerprint/Face ID in device settings.',
        );
        return false;
      }

      // 3. Authenticate with biometric sensor
      final authenticated = await _biometricService.authenticate(
        reason: 'Touch the fingerprint sensor to login',
      );

      if (!authenticated) {
        state = AuthState.error('Authentication cancelled. Please try again or use email login.');
        return false;
      }

      // 4. Biometric success - create user session
      // In production, would retrieve stored credentials and validate with backend
      final user = User(
        id: 'user-001',
        email: 'dr.siti@hospital.com',
        fullName: 'Dr. Siti Rahayu',
        role: UserRole.attending,
        hospitalId: 'hospital-001',
        hospitalName: 'Dr. Soetomo Hospital',
        wardId: 'ward-nicu',
        wardName: 'NICU',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      state = AuthState.authenticated(user);
      return true;
    } catch (e) {
      state = AuthState.error('Biometric error. Please use email login instead.');
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    state = AuthState.loading();

    // Clear stored credentials
    await Future.delayed(const Duration(milliseconds: 500));

    state = AuthState.initial();
  }

  /// Clear error message
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }

  String _extractNameFromEmail(String email) {
    final namePart = email.split('@').first;
    final parts = namePart.split('.');
    return parts
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}

/// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final biometricService = ref.watch(biometricServiceProvider);
  return AuthNotifier(biometricService);
});

/// Current user provider (convenience)
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

/// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

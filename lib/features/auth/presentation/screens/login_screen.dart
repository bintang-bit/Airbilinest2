import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/validation.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../settings/presentation/providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../../../patient/presentation/screens/main_shell.dart';

/// Login screen following PRD-003 layout specifications
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      final success = await ref.read(authProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
          );

      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainShell()),
        );
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    final success = await ref.read(authProvider.notifier).loginWithBiometrics();

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xxl),
                
                // Logo
                _buildLogo(),
                const SizedBox(height: AppSpacing.xxl),
                
                // Title
                Text(
                  tr(ref, 'appName'),
                  style: AppTextStyles.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  tr(ref, 'appTagline'),
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                
                // Error message
                if (authState.errorMessage != null) ...[
                  _buildErrorBanner(authState.errorMessage!),
                  const SizedBox(height: AppSpacing.md),
                ],
                
                // Email field
                EmailField(
                  label: tr(ref, 'email'),
                  hint: tr(ref, 'enterYourEmail'),
                  controller: _emailController,
                  validator: ValidationUtils.validateEmail,
                ),
                const SizedBox(height: AppSpacing.md),
                
                // Password field
                PasswordField(
                  label: tr(ref, 'password'),
                  hint: tr(ref, 'enterYourPassword'),
                  controller: _passwordController,
                  validator: ValidationUtils.validatePassword,
                ),
                const SizedBox(height: AppSpacing.md),
                
                // Remember me checkbox
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() => _rememberMe = value ?? false);
                      },
                      activeColor: AppColors.primary,
                    ),
                    Text(tr(ref, 'rememberMe')),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // TODO: Navigate to forgot password
                      },
                      child: Text(tr(ref, 'forgotPassword')),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                
                // Login button
                CustomButton(
                  label: tr(ref, 'login'),
                  onPressed: authState.isLoading ? null : _handleLogin,
                  isLoading: authState.isLoading,
                  isFullWidth: true,
                  size: ButtonSize.large,
                ),
                const SizedBox(height: AppSpacing.lg),
                
                // Divider with "OR"
                _buildDivider(),
                const SizedBox(height: AppSpacing.lg),
                
                // Biometric login
                CustomButton(
                  label: tr(ref, 'loginWithBiometrics'),
                  onPressed: authState.isLoading ? null : _handleBiometricLogin,
                  variant: ButtonVariant.outline,
                  icon: Icons.fingerprint,
                  isFullWidth: true,
                ),
                const SizedBox(height: AppSpacing.xxl),
                
                // Language selector
                _buildLanguageSelector(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(
          Icons.child_care,
          size: 50,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () {
              ref.read(authProvider.notifier).clearError();
            },
            color: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            tr(ref, 'or'),
            style: AppTextStyles.caption,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildLanguageSelector() {
    final currentLocale = ref.watch(languageProvider);
    
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppBorderRadius.round),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${tr(ref, 'language')}: '),
            _LanguageButton(
              flag: '🇮🇩',
              isSelected: currentLocale.languageCode == 'id',
              onTap: () {
                ref.read(languageProvider.notifier).setLocale(AppLocales.indonesian);
              },
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text('/'),
            const SizedBox(width: AppSpacing.sm),
            _LanguageButton(
              flag: '🇬🇧',
              isSelected: currentLocale.languageCode == 'en',
              onTap: () {
                ref.read(languageProvider.notifier).setLocale(AppLocales.english);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.2) : null,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          flag,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}

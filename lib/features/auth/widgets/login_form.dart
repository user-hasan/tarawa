import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_auth_service.dart';

/// The credential form of the login screen (TAR-04).
///
/// Owns its text controllers and validation state. On a successful
/// [AuthService.signIn] it reports back through [onAuthenticated]; the
/// surrounding screen owns session handling and navigation. Field errors are
/// Arabic and inline; a rejected credential pair shows one generic banner so
/// the UI never reveals which half was wrong.
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  final AuthService authService;

  /// Called with the authenticated email and the remember-me choice.
  final void Function(String email, bool rememberMe) onAuthenticated;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _credentialError;

  /// Field-level revalidation starts only after the first submit attempt,
  /// so untouched fields stay quiet while typing before any submit.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'أدخل البريد الإلكتروني';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'أدخل بريدًا إلكترونيًا صحيحًا';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'أدخل كلمة المرور';
    }
    if ((value ?? '').length < 6) {
      return 'كلمة المرور قصيرة جدًا';
    }
    return null;
  }

  void _clearCredentialError() {
    if (_credentialError != null) {
      setState(() => _credentialError = null);
    }
  }

  Future<void> _submit() async {
    if (_isLoading) {
      return;
    }
    if (_autovalidateMode == AutovalidateMode.disabled) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isLoading = true;
      _credentialError = null;
    });

    final AuthResult result = await widget.authService.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);
    if (result.success) {
      widget.onAuthenticated(result.email!, _rememberMe);
    } else {
      setState(() => _credentialError = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('تسجيل الدخول', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'أهلًا بعودتك إلى نظام طراوة لمراقبة جودة مياه الري.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _emailController,
            label: 'البريد الإلكتروني',
            hint: 'admin@tarawa.app',
            prefixIcon: Icons.mail_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            enabled: !_isLoading,
            validator: _validateEmail,
            onChanged: (_) => _clearCredentialError(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _passwordController,
            label: 'كلمة المرور',
            hint: '••••••',
            prefixIcon: Icons.lock_outlined,
            obscureText: _obscurePassword,
            enabled: !_isLoading,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            onChanged: (_) => _clearCredentialError(),
            validator: _validatePassword,
            suffix: IconButton(
              tooltip: _obscurePassword
                  ? 'إظهار كلمة المرور'
                  : 'إخفاء كلمة المرور',
              onPressed: _isLoading
                  ? null
                  : () => setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('تذكّرني', style: AppTextStyles.bodyMedium),
            value: _rememberMe,
            onChanged: _isLoading
                ? null
                : (bool? value) => setState(() => _rememberMe = value ?? false),
          ),
          if (_credentialError != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.dangerLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.danger),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.danger,
                      size: AppSpacing.lg,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _credentialError!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: _isLoading ? 'جارٍ تسجيل الدخول…' : 'تسجيل الدخول',
            icon: Icons.login,
            expand: true,
            isLoading: _isLoading,
            semanticsLabel: _isLoading
                ? 'جارٍ تسجيل الدخول، يرجى الانتظار'
                : 'تسجيل الدخول',
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'حساب تجريبي للعرض فقط: ${MockAuthService.demoEmail} / 123456 — '
            'لا توجد مصادقة حقيقية أو تخزين لكلمات المرور في هذه النسخة.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

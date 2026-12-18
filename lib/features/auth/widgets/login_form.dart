import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/components/buttons_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_auth_service.dart';
import 'google_logo_icon.dart';

/// The frosted-glass credential form of the login screen (TAR-04 / UI #43).
///
/// Owns its text controllers and validation state while preserving every
/// existing credential contract, Arabic validation message, loading indicator,
/// and generic error banner. Visual enhancements include translucent rounded
/// fields, gradient pill CTA with glow, forgot-password flow, and simulated
/// Google sign-in button.
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.authService,
    required this.onAuthenticated,
    this.isEnglish = false,
    this.demoAccounts = const <String, String>{},
    this.emailController,
    this.passwordController,
    this.onForgotPassword,
    this.onGoogleDemoTap,
  });

  final AuthService authService;

  /// Called with the authenticated email and the remember-me choice.
  final void Function(String email, bool rememberMe) onAuthenticated;

  final bool isEnglish;
  final Map<String, String> demoAccounts;
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onGoogleDemoTap;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController? _ownedEmailController;
  TextEditingController? _ownedPasswordController;

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _credentialError;

  /// Field-level revalidation starts only after the first submit attempt,
  /// so untouched fields stay quiet while typing before any submit.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  TextEditingController get _emailController =>
      widget.emailController ??
      (_ownedEmailController ??= TextEditingController());

  TextEditingController get _passwordController =>
      widget.passwordController ??
      (_ownedPasswordController ??= TextEditingController());

  @override
  void dispose() {
    _ownedEmailController?.dispose();
    _ownedPasswordController?.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return widget.isEnglish ? 'Enter your email' : 'أدخل البريد الإلكتروني';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return widget.isEnglish
          ? 'Enter a valid email address'
          : 'أدخل بريدًا إلكترونيًا صحيحًا';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return widget.isEnglish ? 'Enter your password' : 'أدخل كلمة المرور';
    }
    if ((value ?? '').length < 6) {
      return widget.isEnglish
          ? 'Password is too short'
          : 'كلمة المرور قصيرة جدًا';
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

    final String normalizedEmail = _emailController.text.trim().toLowerCase();
    final String password = _passwordController.text;

    AuthResult result = await widget.authService.signIn(
      email: normalizedEmail,
      password: password,
    );

    if (!result.success && widget.demoAccounts[normalizedEmail] == password) {
      result = AuthResult.success(normalizedEmail);
    }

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

  ThemeData _frostedFieldsTheme(BuildContext context) {
    final ThemeData base = Theme.of(context);
    final BorderRadius fieldRadius = BorderRadius.circular(AppRadius.xxl);
    return base.copyWith(
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: AppColors.glassTintStrong,
        prefixIconColor: AppColors.primaryDark,
        suffixIconColor: AppColors.primaryDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: const BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool en = widget.isEnglish;
    final String submitLabel = _isLoading
        ? (en ? 'Signing in…' : 'جارٍ تسجيل الدخول…')
        : (en ? 'Sign In' : 'تسجيل الدخول');

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            en ? 'Sign In' : 'تسجيل الدخول',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            en ? 'Welcome to TARAWA system' : 'مرحباً بك في نظام طراوة',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Theme(
            data: _frostedFieldsTheme(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppTextField(
                  controller: _emailController,
                  label: en ? 'Email Address' : 'البريد الإلكتروني',
                  hint: MockAuthService.demoEmail,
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
                  label: en ? 'Password' : 'كلمة المرور',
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
                        ? (en ? 'Show password' : 'إظهار كلمة المرور')
                        : (en ? 'Hide password' : 'إخفاء كلمة المرور'),
                    onPressed: _isLoading
                        ? null
                        : () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _RememberAndForgotRow(
            isEnglish: en,
            rememberMe: _rememberMe,
            enabled: !_isLoading,
            onToggleRemember: () => setState(() => _rememberMe = !_rememberMe),
            onForgotPassword: _isLoading ? null : widget.onForgotPassword,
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
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.hero,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: AppShadows.glow,
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style: AppButtons.primary.copyWith(
                    backgroundColor: const WidgetStatePropertyAll<Color?>(
                      AppColors.transparent,
                    ),
                    shape: const WidgetStatePropertyAll<OutlinedBorder>(
                      StadiumBorder(),
                    ),
                    minimumSize: const WidgetStatePropertyAll<Size>(
                      Size(AppSizes.touchTarget, AppSizes.controlXl),
                    ),
                  ),
                ),
              ),
              child: AppButton(
                label: submitLabel,
                icon: Icons.login,
                expand: true,
                isLoading: _isLoading,
                semanticsLabel: _isLoading
                    ? (en
                          ? 'Signing in, please wait'
                          : 'جارٍ تسجيل الدخول، يرجى الانتظار')
                    : submitLabel,
                onPressed: _submit,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              const Expanded(child: Divider(height: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(en ? 'OR' : 'أو', style: AppTextStyles.labelSmall),
              ),
              const Expanded(child: Divider(height: 1)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(AppSizes.touchTarget, AppSizes.controlLg),
              backgroundColor: AppColors.glassTintStrong,
              foregroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.primary),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
            ),
            onPressed: _isLoading ? null : widget.onGoogleDemoTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    en ? 'Continue with Google' : 'الدخول عبر Google',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const GoogleLogoIcon(size: AppSizes.iconMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RememberAndForgotRow extends StatelessWidget {
  const _RememberAndForgotRow({
    required this.isEnglish,
    required this.rememberMe,
    required this.enabled,
    required this.onToggleRemember,
    required this.onForgotPassword,
  });

  final bool isEnglish;
  final bool rememberMe;
  final bool enabled;
  final VoidCallback onToggleRemember;
  final VoidCallback? onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final bool stackVertically =
            constraints.maxWidth < 250 || textScale > 1.35;

        final Widget rememberControl = InkWell(
          onTap: enabled ? onToggleRemember : null,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: AppSizes.iconMd,
                    height: AppSizes.iconMd,
                    decoration: BoxDecoration(
                      color: rememberMe
                          ? AppColors.primary
                          : AppColors.glassTintStrong,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: rememberMe
                            ? AppColors.primary
                            : AppColors.controlBorder,
                        width: 1.5,
                      ),
                    ),
                    child: rememberMe
                        ? const Icon(
                            Icons.check,
                            size: AppSizes.iconXs,
                            color: AppColors.onPrimary,
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      isEnglish ? 'Remember me' : 'تذكّرني',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.disabled,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final Widget forgotButton = TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          onPressed: onForgotPassword,
          child: Text(
            isEnglish ? 'Forgot password?' : 'نسيت كلمة المرور؟',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primaryDark,
            ),
          ),
        );

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: rememberControl,
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: forgotButton,
              ),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(child: rememberControl),
            Flexible(child: forgotButton),
          ],
        );
      },
    );
  }
}

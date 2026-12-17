import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../routes/demo_session.dart';
import '../data/mock_auth_service.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_demo_sheets.dart';
import '../widgets/login_brand_panel.dart';
import '../widgets/login_form.dart';

/// Redesigned TAR-04 login screen (route `/login`, UI redesign #43).
///
/// Renders the frosted-glass authentication card over the approved sunlit
/// agricultural backdrop with soft mint-to-canvas gradients and leaf accents.
/// On phones (< 720px), the brand panel stacks above the glass card; from
/// 720px up, the brand showcase and glass card sit side by side cleanly.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.session,
    required this.authService,
  });

  final DemoSession session;
  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const double _wideBreakpoint = 720;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final Map<String, String> _demoAccounts = <String, String>{};

  late final AnimationController _entranceController;
  bool _entranceStarted = false;
  bool _isEnglish = false;

  Animation<double> get _headerFade => CurvedAnimation(
    parent: _entranceController,
    curve: const Interval(0.0, 0.7, curve: AppMotion.entrance),
  );

  Animation<double> get _cardFade => CurvedAnimation(
    parent: _entranceController,
    curve: const Interval(0.2, 1.0, curve: AppMotion.entrance),
  );

  Animation<Offset> get _cardSlide =>
      Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: const Interval(0.2, 1.0, curve: AppMotion.entrance),
        ),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted) {
      return;
    }
    _entranceStarted = true;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _entranceController = AnimationController(
      vsync: this,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onAuthenticated(String email, bool rememberMe) {
    widget.session.signIn(email: email, rememberMe: rememberMe);
    Navigator.of(context).pushReplacementNamed(AppRouteNames.dashboard);
  }

  void _fillDemoCredentials() {
    _emailController.text = MockAuthService.demoEmail;
    _passwordController.text = '123456';
  }

  void _openForgotPassword() {
    showForgotPasswordSheet(
      context,
      isEnglish: _isEnglish,
      initialEmail: _emailController.text.trim(),
      onFillDemoCredentials: _fillDemoCredentials,
    );
  }

  void _openGoogleDemo() {
    showGoogleDemoSheet(
      context,
      isEnglish: _isEnglish,
      onConfirmDemoGoogle: () =>
          _onAuthenticated(MockAuthService.demoEmail, true),
    );
  }

  void _openSignUp() {
    showDemoSignUpSheet(
      context,
      isEnglish: _isEnglish,
      onAccountCreated: (String name, String email, String password) {
        setState(() => _demoAccounts[email] = password);
        _emailController.text = email;
        _passwordController.text = password;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEnglish
                  ? 'Demo account created for $name. Ready to sign in.'
                  : 'تم إنشاء الحساب التجريبي ($name) وتعبئته في النموذج.',
            ),
          ),
        );
      },
    );
  }

  Widget _buildAuthColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: LoginForm(
            authService: widget.authService,
            onAuthenticated: _onAuthenticated,
            isEnglish: _isEnglish,
            demoAccounts: _demoAccounts,
            emailController: _emailController,
            passwordController: _passwordController,
            onForgotPassword: _openForgotPassword,
            onGoogleDemoTap: _openGoogleDemo,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SignUpPromptRow(isEnglish: _isEnglish, onSignUp: _openSignUp),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _isEnglish
              ? 'Demo preview only: ${MockAuthService.demoEmail} / 123456 — no backend authentication. Other screens stay Arabic.'
              : 'حساب تجريبي للعرض فقط: ${MockAuthService.demoEmail} / 123456 — '
                    'لا توجد مصادقة حقيقية أو تخزين لكلمات المرور في هذه النسخة.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget animatedCard = FadeTransition(
      opacity: _cardFade,
      child: SlideTransition(position: _cardSlide, child: _buildAuthColumn()),
    );

    final Widget content = Scaffold(
      backgroundColor: AppColors.canvas,
      body: AuthBackground(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth >= _wideBreakpoint) {
              return SafeArea(
                child: Column(
                  children: <Widget>[
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          0,
                        ),
                        child: LanguageSelectorPill(
                          isEnglish: _isEnglish,
                          onLanguageChanged: (bool value) =>
                              setState(() => _isEnglish = value),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: FadeTransition(
                              opacity: _headerFade,
                              child: LoginBrandPanel(isEnglish: _isEnglish),
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                                vertical: AppSpacing.md,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 460,
                                  ),
                                  child: animatedCard,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    FadeTransition(
                      opacity: _headerFade,
                      child: LoginBrandPanel(
                        compact: true,
                        isEnglish: _isEnglish,
                        onLanguageChanged: (bool value) =>
                            setState(() => _isEnglish = value),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: animatedCard,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (!_isEnglish) {
      return content;
    }

    return Directionality(textDirection: TextDirection.ltr, child: content);
  }
}

class _SignUpPromptRow extends StatelessWidget {
  const _SignUpPromptRow({required this.isEnglish, required this.onSignUp});

  final bool isEnglish;
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      children: <Widget>[
        Text(
          isEnglish ? "Don't have an account?" : 'ليس لديك حساب؟',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          onPressed: onSignUp,
          icon: const Icon(
            Icons.person_add_outlined,
            size: AppSizes.iconSm,
            color: AppColors.primaryDark,
          ),
          label: Text(
            isEnglish ? 'Create new account' : 'إنشاء حساب جديد',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

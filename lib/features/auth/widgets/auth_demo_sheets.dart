import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/mock_auth_service.dart';
import 'google_logo_icon.dart';

/// Opens the frosted demo forgot-password helper sheet so the link is
/// genuinely useful in prototype mode without pretending a backend email reset.
Future<void> showForgotPasswordSheet(
  BuildContext context, {
  required bool isEnglish,
  required String initialEmail,
  required VoidCallback onFillDemoCredentials,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return _ForgotPasswordSheetBody(
        isEnglish: isEnglish,
        initialEmail: initialEmail,
        onFillDemoCredentials: () {
          onFillDemoCredentials();
          Navigator.of(sheetContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEnglish
                    ? 'Demo credentials filled in the form.'
                    : 'تمت تعبئة الحساب التجريبي (${MockAuthService.demoEmail}) في النموذج.',
              ),
            ),
          );
        },
        onSimulateReset: (String email) {
          Navigator.of(sheetContext).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEnglish
                    ? 'Demo notice: reset simulation logged for $email.'
                    : 'محاكاة عرض: تم تسجيل طلب استعادة تجريبي للبريد $email.',
              ),
            ),
          );
        },
      );
    },
  );
}

class _ForgotPasswordSheetBody extends StatefulWidget {
  const _ForgotPasswordSheetBody({
    required this.isEnglish,
    required this.initialEmail,
    required this.onFillDemoCredentials,
    required this.onSimulateReset,
  });

  final bool isEnglish;
  final String initialEmail;
  final VoidCallback onFillDemoCredentials;
  final ValueChanged<String> onSimulateReset;

  @override
  State<_ForgotPasswordSheetBody> createState() =>
      _ForgotPasswordSheetBodyState();
}

class _ForgotPasswordSheetBodyState extends State<_ForgotPasswordSheetBody> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnglish = widget.isEnglish;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: AppSizes.dragHandleWidth,
                height: AppSizes.dragHandleHeight,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isEnglish ? 'Reset Password (Demo)' : 'استعادة كلمة المرور',
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isEnglish
                  ? 'This offline prototype does not send real emails. You can verify a simulated reset or auto-fill the documented demo account.'
                  : 'هذه النسخة التجريبية لا ترسل رسائل بريد حقيقية. يمكنك إرسال طلب محاكاة أو تعبئة حساب العرض الموثّق مباشرة.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _emailController,
              label: isEnglish ? 'Account email' : 'البريد المرتبط بالحساب',
              hint: MockAuthService.demoEmail,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: isEnglish
                  ? 'Fill Demo Account'
                  : 'تعبئة بيانات العرض التجريبية',
              icon: Icons.auto_fix_high_outlined,
              expand: true,
              onPressed: widget.onFillDemoCredentials,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: isEnglish
                  ? 'Simulate Reset Notification'
                  : 'إرسال إشعار استعادة تجريبي',
              variant: AppButtonVariant.outlined,
              expand: true,
              onPressed: () {
                final String email = _emailController.text.trim().isEmpty
                    ? MockAuthService.demoEmail
                    : _emailController.text.trim();
                widget.onSimulateReset(email);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the Google Demo account confirmation sheet (no external OAuth SDK).
Future<void> showGoogleDemoSheet(
  BuildContext context, {
  required bool isEnglish,
  required VoidCallback onConfirmDemoGoogle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: AppSizes.dragHandleWidth,
                  height: AppSizes.dragHandleHeight,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  const GoogleLogoIcon(size: AppSizes.iconXl),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      isEnglish
                          ? 'Google Sign-In (Demo Simulation)'
                          : 'الدخول عبر Google (محاكاة تجريبية)',
                      style: AppTextStyles.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isEnglish
                    ? 'External OAuth is disabled in the offline prototype. Continue using the verified demo administrator profile below.'
                    : 'مصادقة Google الحقيقية غير مفعّلة في النسخة التجريبية. يمكنك المتابعة فورًا باستخدام حساب المدير التجريبي الموثق.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      const CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text(
                          'ط',
                          style: TextStyle(color: AppColors.onPrimary),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              isEnglish
                                  ? 'TARAWA Demo Admin'
                                  : 'مدير نظام طراوة',
                              style: AppTextStyles.titleSmall,
                            ),
                            Text(
                              MockAuthService.demoEmail,
                              textDirection: TextDirection.ltr,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: isEnglish
                    ? 'Continue as Demo Admin'
                    : 'المتابعة والدخول',
                icon: Icons.login,
                expand: true,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  onConfirmDemoGoogle();
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: isEnglish ? 'Cancel' : 'إلغاء',
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Opens an in-memory demo registration sheet so "إنشاء حساب جديد" creates a
/// working local account for the active prototype session.
Future<void> showDemoSignUpSheet(
  BuildContext context, {
  required bool isEnglish,
  required void Function(String name, String email, String password)
  onAccountCreated,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return _DemoSignUpSheetBody(
        isEnglish: isEnglish,
        onAccountCreated: (String name, String email, String password) {
          Navigator.of(sheetContext).pop();
          onAccountCreated(name, email, password);
        },
      );
    },
  );
}

class _DemoSignUpSheetBody extends StatefulWidget {
  const _DemoSignUpSheetBody({
    required this.isEnglish,
    required this.onAccountCreated,
  });

  final bool isEnglish;
  final void Function(String name, String email, String password)
  onAccountCreated;

  @override
  State<_DemoSignUpSheetBody> createState() => _DemoSignUpSheetBodyState();
}

class _DemoSignUpSheetBodyState extends State<_DemoSignUpSheetBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    widget.onAccountCreated(
      _nameController.text.trim(),
      _emailController.text.trim().toLowerCase(),
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool en = widget.isEnglish;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: AppSizes.dragHandleWidth,
                  height: AppSizes.dragHandleHeight,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                en ? 'Create Demo Account' : 'إنشاء حساب تجريبي جديد',
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                en ? 'Stored in memory only for the current session.' : 'يُحفظ الحساب مؤقتًا في الذاكرة لتجربة الدخول خلال الجلسة الحالية.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _nameController,
                label: en ? 'Full Name' : 'الاسم الكامل',
                prefixIcon: Icons.person_outline,
                validator: (String? v) => (v ?? '').trim().length < 2
                    ? (en ? 'Enter your full name' : 'أدخل الاسم الكامل')
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _emailController,
                label: en ? 'Email' : 'البريد الإلكتروني للحساب',
                hint: 'farmer@tarawa.app',
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (String? v) {
                  final String trimmed = (v ?? '').trim();
                  if (trimmed.isEmpty) {
                    return en ? 'Enter email' : 'أدخل البريد الإلكتروني';
                  }
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(trimmed)) {
                    return en
                        ? 'Enter a valid email'
                        : 'أدخل بريدًا إلكترونيًا صحيحًا';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _passwordController,
                label: en ? 'Password' : 'كلمة المرور الجديدة',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                validator: (String? v) => (v ?? '').length < 6
                    ? (en
                          ? 'Password must be at least 6 chars'
                          : 'يجب أن تكون 6 أحرف على الأقل')
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: en ? 'Create & Fill Login' : 'إنشاء وتعبئة الحساب',
                icon: Icons.person_add_outlined,
                expand: true,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

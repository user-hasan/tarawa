import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_widgets.dart';
import '../../routes/app_routes.dart';
import '../../routes/demo_session.dart';
import '../shell/app_logo.dart';

/// TAR-02 demo entry page (route `/login`).
///
/// There is intentionally **no credential form**: the single button marks the
/// [DemoSession] as entered and replaces the route with the dashboard, which
/// [RouteGuard] then allows. Real authentication arrives in TAR-04.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.session});

  final DemoSession session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Align(
                    alignment: Alignment.topCenter,
                    child: TarawaLogo(height: 132),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'طراوة',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'نظام مراقبة جودة مياه الري',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    elevated: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          'تسجيل دخول تجريبي',
                          style: AppTextStyles.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'وضع تجريبي مؤقت لاختبار بنية التنقّل في TAR-02. '
                          'لا توجد بيانات اعتماد حقيقية، وسيُستبدل هذا الدخول '
                          'بنظام مصادقة فعلي في مرحلة لاحقة.',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: 'الدخول كمستخدم تجريبي',
                          icon: Icons.login,
                          expand: true,
                          onPressed: () {
                            session.loginAsDemo();
                            Navigator.of(context)
                                .pushReplacementNamed(AppRouteNames.dashboard);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'بيانات تجريبية — لا تُستخدم أي بيانات حقيقية في هذا الإصدار',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

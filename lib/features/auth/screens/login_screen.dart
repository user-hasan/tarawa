import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../routes/demo_session.dart';
import '../data/mock_auth_service.dart';
import '../widgets/login_brand_panel.dart';
import '../widgets/login_form.dart';

/// TAR-04 login screen (route `/login`).
///
/// Layout: on phones the brand panel compacts to a header above the form
/// card; from 720px up the brand panel becomes a full side panel and the form
/// sits in a centered card. Content scrolls with the keyboard open, so no
/// overflow occurs on small heights. On success the session is marked via
/// [DemoSession.signIn] and the route is replaced with the dashboard.
class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.session,
    required this.authService,
  });

  final DemoSession session;
  final AuthService authService;

  static const double _wideBreakpoint = 720;

  void _onAuthenticated(BuildContext context, String email, bool rememberMe) {
    session.signIn(email: email, rememberMe: rememberMe);
    Navigator.of(context).pushReplacementNamed(AppRouteNames.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final LoginForm form = LoginForm(
      authService: authService,
      onAuthenticated: (String email, bool rememberMe) =>
          _onAuthenticated(context, email, rememberMe),
    );
    final Widget formCard = AppCard(elevated: true, child: form);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth >= _wideBreakpoint) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Expanded(child: LoginBrandPanel()),
                Expanded(
                  child: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xxl,
                            ),
                            child: formCard,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const LoginBrandPanel(compact: true),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: formCard,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

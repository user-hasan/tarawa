import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../routes/app_routes.dart';
import '../../routes/demo_session.dart';
import '../../routes/route_guard.dart';
import '../shell/app_logo.dart';

/// One-time Flutter splash shown after the native launch splash (TAR-04).
///
/// Plays a short fade/scale entrance for the official logo, then replaces
/// itself with the guarded destination (`/dashboard` when signed in,
/// `/login` otherwise). It renders only as the initial `/splash` route, so
/// it appears exactly once per app launch and never on back navigation.
/// With reduced motion enabled the entrance is skipped instantly.
class AppSplashScreen extends StatefulWidget {
  const AppSplashScreen({super.key, required this.session});

  final DemoSession session;

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _navigated = false;

  Animation<double> get _logoFade => CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.7, curve: Curves.easeOut),
  );

  Animation<double> get _textFade => CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 1, curve: Curves.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _controller =
        AnimationController(
          vsync: this,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 1200),
        )..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) {
            _goNext();
          }
        });
    _controller.forward();
  }

  void _goNext() {
    if (_navigated || !mounted) {
      return;
    }
    _navigated = true;
    final String target = RouteGuard.resolve(
      AppRouteNames.dashboard,
      widget.session,
    );
    Navigator.of(context).pushReplacementNamed(target);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> scale = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: scale,
                child: const TarawaLogo(height: 144),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FadeTransition(
              opacity: _textFade,
              child: Text('طراوة', style: AppTextStyles.displayMedium),
            ),
            const SizedBox(height: AppSpacing.xs),
            FadeTransition(
              opacity: _textFade,
              child: Text(
                'نظام مراقبة جودة مياه الري',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

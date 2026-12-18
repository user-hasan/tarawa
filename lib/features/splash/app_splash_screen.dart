import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_opacity.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../routes/app_routes.dart';
import '../../routes/demo_session.dart';
import '../../routes/route_guard.dart';
import '../auth/widgets/auth_background.dart';
import '../auth/widgets/brand_lockup.dart';

/// One-time Flutter splash shown after the native launch splash (TAR-04).
///
/// Shares the frosted agricultural identity with the login screen: plays a
/// subtle entrance for the official logo inside a luminous frosted disc, then
/// replaces itself with `/dashboard` when signed in or `/login` otherwise.
/// Respects reduced-motion preferences so entrances skip immediately.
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

  Animation<double> get _emblemFade => CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.65, curve: AppMotion.entrance),
  );

  Animation<double> get _emblemScale => Tween<double>(
    begin: 0.92,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.entrance));

  Animation<double> get _footerFade => CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 1.0, curve: AppMotion.entrance),
  );

  Animation<Offset> get _footerSlide =>
      Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.35, 1.0, curve: AppMotion.entrance),
        ),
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
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FadeTransition(
                    opacity: _emblemFade,
                    child: ScaleTransition(
                      scale: _emblemScale,
                      child: const BrandLockup(showSubtitle: true),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FadeTransition(
                    opacity: _footerFade,
                    child: SlideTransition(
                      position: _footerSlide,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.glassTintStrong,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox.square(
                                dimension: AppSizes.iconXs,
                                child: CircularProgressIndicator(
                                  strokeWidth: AppSizes.spinnerStroke,
                                  color: AppColors.primary.withValues(
                                    alpha: AppOpacity.soft,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  'جارٍ تهيئة النظام…',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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

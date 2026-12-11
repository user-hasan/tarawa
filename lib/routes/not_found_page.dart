import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_sizes.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/app_widgets.dart';
import 'app_routes.dart';

/// Shown for every path [parseAppRoute] cannot match.
///
/// Standalone (its own [Scaffold]) because an unknown route has no active
/// shell section to highlight.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.path});

  /// The unknown path that was requested, when known.
  final String? path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxNarrow,
              ),
              child: AppCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.search_off_outlined,
                      size: AppSizes.iconXl,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'الصفحة غير موجودة',
                      style: AppTextStyles.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      path == null
                          ? 'المسار المطلوب غير معروف في تطبيق طراوة.'
                          : 'المسار «$path» غير معروف في تطبيق طراوة.',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        AppButton(
                          label: 'الذهاب إلى الرئيسية',
                          icon: Icons.home_outlined,
                          onPressed: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRouteNames.dashboard),
                        ),
                        AppButton(
                          label: 'العودة',
                          variant: AppButtonVariant.outlined,
                          icon: Icons.arrow_back,
                          onPressed: () {
                            final NavigatorState navigator = Navigator.of(
                              context,
                            );
                            if (navigator.canPop()) {
                              navigator.pop();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

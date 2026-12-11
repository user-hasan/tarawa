import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_sizes.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/widgets/app_widgets.dart';
import 'app_routes.dart';

/// Unified placeholder body for every TAR-02 section whose real screen arrives
/// in a later stage.
///
/// It states plainly that the page is temporary, shows the canonical path (and
/// the demo id on detail routes), and offers working back/home navigation so
/// the shell can be exercised end to end. Rendered inside [AppShell], so it
/// must not create its own [Scaffold].
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.route});

  final ParsedAppRoute route;

  @override
  Widget build(BuildContext context) {
    final AppDestination? destination = route.destination;
    final String title = destination?.label ?? route.sectionPath;
    final bool canOpenDetail =
        !route.isDetail && detailSectionPaths.contains(route.sectionPath);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.contentMaxNarrow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Icon(
                              destination?.icon ?? Icons.place_outlined,
                              color: AppColors.primaryDark,
                              size: AppSizes.iconLg,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(title, style: AppTextStyles.headlineSmall),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                route.isDetail
                                    ? '${route.sectionPath}/${route.id}'
                                    : route.sectionPath,
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'صفحة مؤقتة ضمن TAR-02 لبنية التنقّل والهيكل، وستُنفّذ '
                      'شاشتها الفعلية في مرحلة لاحقة. لا تحتوي هذه الصفحة على '
                      'بيانات حقيقية.',
                      style: AppTextStyles.bodyMedium,
                    ),
                    if (route.isDetail) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'معرّف تجريبي: ${route.id}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  if (canOpenDetail)
                    AppButton(
                      label: 'فتح صفحة تفاصيل تجريبية',
                      variant: AppButtonVariant.outlined,
                      icon: Icons.open_in_new,
                      onPressed: () =>
                          Navigator.of(context)
                              .pushNamed('${route.sectionPath}/demo-1'),
                    ),
                  AppButton(
                    label: 'الذهاب إلى الرئيسية',
                    icon: Icons.home_outlined,
                    onPressed: route.sectionPath == AppRouteNames.dashboard
                        ? null
                        : () =>
                              Navigator.of(context)
                                  .pushNamed(AppRouteNames.dashboard),
                  ),
                  AppButton(
                    label: 'العودة',
                    variant: AppButtonVariant.text,
                    icon: Icons.arrow_back,
                    onPressed: () {
                      final NavigatorState navigator = Navigator.of(context);
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        navigator.pushNamed(AppRouteNames.dashboard);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

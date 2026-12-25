import 'package:flutter/material.dart';

import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/state/app_scope.dart';
import '../../../shared/state/app_store.dart';
import '../../alerts/models/alert.dart';
import '../../farms/models/farm.dart';
import '../../lab_results/models/lab_result.dart';
import '../../water_sources/models/water_source.dart';
import '../../water_tests/models/water_test.dart';
import '../widgets/dashboard_hero_banner.dart';
import '../widgets/dashboard_kpi_grid.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/recent_activity.dart';
import '../widgets/recent_alerts.dart';
import '../widgets/tests_chart.dart';
import '../widgets/water_quality_summary.dart';

/// Dashboard overview (TAR-05): live KPIs from the [AppStore].
///
/// Every number is derived from the store at build time, so any CRUD through
/// the store is reflected on the next frame. Cards navigate to their
/// sections; with a completely empty store the page shows a single empty
/// state instead of misleading zeroes.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// Wide breakpoint above which summary/chart and alerts/activity sit
  /// side by side.
  static const double _wideBreakpoint = 1024;

  WaterStatusCounts _statusCounts(AppStore store) {
    int good = 0;
    int warning = 0;
    int danger = 0;
    int unknown = 0;
    for (final WaterTest test in store.waterTestList) {
      switch (test.status) {
        case WaterTestStatus.good:
          good++;
        case WaterTestStatus.warning:
          warning++;
        case WaterTestStatus.danger:
          danger++;
        case WaterTestStatus.unknown:
          unknown++;
      }
    }
    return (good: good, warning: warning, danger: danger, unknown: unknown);
  }

  List<DashboardActivityEvent> _activityEvents(AppStore store) {
    final List<DashboardActivityEvent> events = <DashboardActivityEvent>[];
    final List<WaterTest> tests = List<WaterTest>.of(store.waterTestList)
      ..sort((WaterTest a, WaterTest b) => b.date.compareTo(a.date));
    for (final WaterTest test in tests.take(2)) {
      final String sourceName =
          store.waterSources.getById(test.sourceId)?.name ?? test.sourceId;
      events.add(
        DashboardActivityEvent(
          icon: Icons.science_outlined,
          title: 'فحص مياه جديد — $sourceName',
          date: test.date,
          path: '${AppRouteNames.waterTests}/${test.id}',
        ),
      );
    }
    final List<Alert> labs = List<Alert>.of(store.alertList)
      ..sort((Alert a, Alert b) => b.date.compareTo(a.date));
    for (final Alert alert in labs.take(2)) {
      events.add(
        DashboardActivityEvent(
          icon: Icons.notifications_outlined,
          title: 'تنبيه: ${alert.title}',
          date: alert.date,
          path: '${AppRouteNames.alerts}/${alert.id}',
        ),
      );
    }
    final List<LabResult> results = List<LabResult>.of(store.labResultList)
      ..sort((LabResult a, LabResult b) => b.date.compareTo(a.date));
    for (final LabResult result in results.take(2)) {
      events.add(
        DashboardActivityEvent(
          icon: Icons.biotech_outlined,
          title: 'نتيجة مختبر — ${result.reportNo}',
          date: result.date,
          path: '${AppRouteNames.labResults}/${result.id}',
        ),
      );
    }
    events.sort(
      (DashboardActivityEvent a, DashboardActivityEvent b) =>
          b.date.compareTo(a.date),
    );
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = AppScope.of(context);
    final NavigatorState navigator = Navigator.of(context);

    final int farmerCount = store.farmerList.length;
    final int farmCount = store.farmList.length;
    final int activeFarmCount = store.farmList
        .where((Farm farm) => farm.status == FarmStatus.active)
        .length;
    final int sourceCount = store.waterSourceList.length;
    final int activeSourceCount = store.waterSourceList
        .where((WaterSource s) => s.status == WaterSourceStatus.active)
        .length;
    final int testCount = store.waterTestList.length;
    final int alertCount = store.alertList.length;
    final int openAlertCount = store.alertList
        .where((Alert a) => a.status == AlertStatus.open)
        .length;
    final WaterStatusCounts counts = _statusCounts(store);
    final bool isEmpty =
        farmerCount == 0 &&
        farmCount == 0 &&
        sourceCount == 0 &&
        testCount == 0 &&
        alertCount == 0;

    final List<Alert> recentAlerts = List<Alert>.of(store.alertList)
      ..sort((Alert a, Alert b) => b.date.compareTo(a.date));

    WaterTest? latestTest;
    if (store.waterTestList.isNotEmpty) {
      final List<WaterTest> sortedTests = List<WaterTest>.of(
        store.waterTestList,
      )..sort((WaterTest a, WaterTest b) => b.date.compareTo(a.date));
      latestTest = sortedTests.first;
    }

    final List<DashboardKpiItem> kpis = <DashboardKpiItem>[
      DashboardKpiItem(
        label: 'المزارعون',
        value: farmerCount,
        icon: Icons.people_outlined,
        caption: 'مزارع مسجل في النظام',
        onTap: () => navigator.pushNamed(AppRouteNames.farmers),
      ),
      DashboardKpiItem(
        label: 'المزارع',
        value: farmCount,
        icon: Icons.agriculture_outlined,
        caption: '${formatAppMetric(context, activeFarmCount)} نشطة',
        onTap: () => navigator.pushNamed(AppRouteNames.farms),
      ),
      DashboardKpiItem(
        label: 'مصادر المياه',
        value: sourceCount,
        icon: Icons.waves_outlined,
        caption: '${formatAppMetric(context, activeSourceCount)} نشطة',
        onTap: () => navigator.pushNamed(AppRouteNames.waterSources),
      ),
      DashboardKpiItem(
        label: 'فحوصات المياه',
        value: testCount,
        icon: Icons.science_outlined,
        caption: latestTest == null
            ? 'لا فحوصات مسجلة بعد'
            : 'آخر حالة: ${waterTestStatusLabel(latestTest.status)}',
        status: latestTest == null
            ? null
            : switch (latestTest.status) {
                WaterTestStatus.good => AppStatus.success,
                WaterTestStatus.warning => AppStatus.warning,
                WaterTestStatus.danger => AppStatus.danger,
                WaterTestStatus.unknown => null,
              },
        onTap: () => navigator.pushNamed(AppRouteNames.waterTests),
      ),
      DashboardKpiItem(
        label: 'التنبيهات',
        value: alertCount,
        icon: Icons.notifications_outlined,
        caption: '${formatAppMetric(context, openAlertCount)} مفتوحة',
        status: openAlertCount > 0 ? AppStatus.warning : AppStatus.success,
        onTap: () => navigator.pushNamed(AppRouteNames.alerts),
      ),
    ];

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.mintWash),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const DashboardHeroBanner(
                  title: 'مرحبًا بك في طراوة',
                  subtitle: 'نظرة فورية على منظومة الري ومياهها من البيانات التجريبية الحالية.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isEmpty)
                  const AppCard(
                    elevated: true,
                    child: AppEmptyState(
                      icon: Icons.insights_outlined,
                      message: 'لا توجد بيانات لعرضها بعد — ستظهر المؤشرات هنا فور إضافة سجلات تجريبية.',
                    ),
                  )
                else ...<Widget>[
                  DashboardKpiGrid(items: kpis),
                  const SizedBox(height: AppSpacing.lg),
                  DashboardQuickActions(
                    actions: <DashboardQuickActionItem>[
                      DashboardQuickActionItem(
                        label: 'إضافة مزرعة',
                        icon: Icons.eco_outlined,
                        onTap: () => navigator.pushNamed(AppRouteNames.farms),
                      ),
                      DashboardQuickActionItem(
                        label: 'فحص مياه',
                        icon: Icons.science_outlined,
                        onTap: () =>
                            navigator.pushNamed(AppRouteNames.waterTests),
                      ),
                      DashboardQuickActionItem(
                        label: 'عرض التقارير',
                        icon: Icons.bar_chart_rounded,
                        onTap: () =>
                            navigator.pushNamed(AppRouteNames.labResults),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final Widget summary = WaterQualitySummary(
                            counts: counts,
                          );
                          final Widget chart = TestsChart(counts: counts);
                          if (constraints.maxWidth >= _wideBreakpoint) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(child: summary),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(child: chart),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              summary,
                              const SizedBox(height: AppSpacing.lg),
                              chart,
                            ],
                          );
                        },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final Widget alerts = RecentAlerts(
                            alerts: recentAlerts,
                            onTapAlert: (Alert alert) => navigator.pushNamed(
                              '${AppRouteNames.alerts}/${alert.id}',
                            ),
                          );
                          final Widget activity = RecentActivity(
                            events: _activityEvents(store),
                            onTapEvent: (DashboardActivityEvent event) =>
                                navigator.pushNamed(event.path),
                          );
                          if (constraints.maxWidth >= _wideBreakpoint) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(child: alerts),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(child: activity),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              alerts,
                              const SizedBox(height: AppSpacing.lg),
                              activity,
                            ],
                          );
                        },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

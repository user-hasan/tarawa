import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/mock_auth_service.dart';
import 'routes/app_router.dart';
import 'routes/app_routes.dart';
import 'routes/demo_session.dart';
import 'shared/state/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Arabic is the default locale for the prototype.
  Intl.defaultLocale = AppConstants.defaultLocale.toLanguageTag();
  await initializeDateFormatting(AppConstants.defaultLocale.toLanguageTag());

  runApp(const TarawaApp());
}

/// Root widget for the TARAWA prototype (TAR-02 routing + shell).
///
/// Navigation is centralized in [AppRouter]: the initial route is the
/// one-time splash, [RouteGuard] redirects signed-out sessions to the login
/// page, and every known section renders inside the responsive [AppShell]
/// from `features/shell`. A [DemoSession] can be injected for tests.
class TarawaApp extends StatefulWidget {
  const TarawaApp({super.key, this.session, this.store});

  /// Demo session to use, or `null` to create a signed-out one.
  final DemoSession? session;

  /// App store to use for data screens, or `null` to create a seeded one.
  final AppStore? store;

  @override
  State<TarawaApp> createState() => _TarawaAppState();
}

class _TarawaAppState extends State<TarawaApp> {
  late final DemoSession _session;
  late final AppStore _store;
  late final AppRouter _router;

  @override
  void initState() {
    super.initState();
    _session = widget.session ?? DemoSession();
    _store = widget.store ?? AppStore();
    _router = AppRouter(
      _session,
      authService: MockAuthService(),
      store: _store,
    );
  }

  @override
  void dispose() {
    // Only dispose objects we created; injected ones are test-owned.
    if (widget.session == null) {
      _session.dispose();
    }
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: AppConstants.defaultLocale,
      supportedLocales: AppConstants.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRouteNames.splash,
      onGenerateRoute: _router.generateRoute,
      onUnknownRoute: _router.generateRoute,
    );
  }
}

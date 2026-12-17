import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tarawa/core/widgets/app_widgets.dart';
import 'package:tarawa/features/auth/data/mock_auth_service.dart';
import 'package:tarawa/features/auth/screens/login_screen.dart';
import 'package:tarawa/features/auth/widgets/auth_background.dart';
import 'package:tarawa/features/auth/widgets/brand_lockup.dart';
import 'package:tarawa/features/auth/widgets/google_logo_icon.dart';
import 'package:tarawa/features/auth/widgets/login_brand_panel.dart';
import 'package:tarawa/features/dashboard/screens/dashboard_screen.dart';
import 'package:tarawa/features/splash/app_splash_screen.dart';
import 'package:tarawa/main.dart';
import 'package:tarawa/routes/demo_session.dart';

/// Pumps the real app signed-out at the given surface size.
Future<void> pumpSignedOut(
  WidgetTester tester, {
  required DemoSession session,
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(TarawaApp(session: session));
  await tester.pumpAndSettle();
}

Finder emailField() => find.byType(TextFormField).first;
Finder passwordField() => find.byType(TextFormField).last;
Finder submitButton() => find.widgetWithText(AppButton, 'تسجيل الدخول');

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  group('MockAuthService', () {
    test('accepts only the documented demo account', () async {
      const MockAuthService service = MockAuthService(delay: Duration.zero);
      final AuthResult ok = await service.signIn(
        email: '  Admin@Tarawa.App ',
        password: '123456',
      );
      expect(ok.success, isTrue);
      expect(ok.email, 'admin@tarawa.app');

      final AuthResult wrongPassword = await service.signIn(
        email: 'admin@tarawa.app',
        password: 'wrong-pass',
      );
      expect(wrongPassword.success, isFalse);
      expect(wrongPassword.message, MockAuthService.invalidCredentialsMessage);

      final AuthResult unknownUser = await service.signIn(
        email: 'someone@example.com',
        password: '123456',
      );
      expect(unknownUser.success, isFalse);
    });
  });

  group('Login screen', () {
    testWidgets('shows brand, fields, remember-me and demo hint', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(tester, session: DemoSession());

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('تذكّرني'), findsOneWidget);
      expect(find.textContaining('حساب تجريبي للعرض'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty submit shows Arabic field errors without navigating', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
      expect(find.text('أدخل كلمة المرور'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(session.isSignedIn, isFalse);
    });

    testWidgets('malformed email and short password are rejected inline', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(tester, session: DemoSession());

      await tester.enterText(emailField(), 'not-an-email');
      await tester.enterText(passwordField(), '123');
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
      expect(find.text('كلمة المرور قصيرة جدًا'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('email without a domain part is rejected inline', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(tester, session: DemoSession());

      await tester.enterText(emailField(), 'admin@tarawa.');
      await tester.enterText(passwordField(), '123456');
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
      expect(
        find.text(MockAuthService.invalidCredentialsMessage),
        findsNothing,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('field errors revalidate on change after first submit', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(tester, session: DemoSession());

      await tester.tap(submitButton());
      await tester.pumpAndSettle();
      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
      expect(find.text('أدخل كلمة المرور'), findsOneWidget);

      // Fixing the email clears only its own error, without a resubmit.
      await tester.enterText(emailField(), 'admin@tarawa.app');
      await tester.pumpAndSettle();
      expect(find.text('أدخل البريد الإلكتروني'), findsNothing);
      expect(find.text('أدخل كلمة المرور'), findsOneWidget);

      await tester.enterText(passwordField(), '123456');
      await tester.pumpAndSettle();
      expect(find.text('أدخل البريد الإلكتروني'), findsNothing);
      expect(find.text('أدخل كلمة المرور'), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('wrong credentials show a generic Arabic error', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      await tester.enterText(emailField(), 'admin@tarawa.app');
      await tester.enterText(passwordField(), '000000');
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(
        find.text(MockAuthService.invalidCredentialsMessage),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(session.isSignedIn, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('visibility toggle switches password obscuring', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(tester, session: DemoSession());

      bool passwordObscured() => tester
          .widget<EditableText>(
            find.descendant(
              of: passwordField(),
              matching: find.byType(EditableText),
            ),
          )
          .obscureText;
      expect(passwordObscured(), isTrue);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      expect(passwordObscured(), isFalse);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();
      expect(passwordObscured(), isTrue);
    });

    testWidgets('correct demo login enters dashboard and stores session', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      await tester.enterText(emailField(), 'admin@tarawa.app');
      await tester.enterText(passwordField(), '123456');
      await tester.tap(find.text('تذكّرني'));
      await tester.pumpAndSettle();
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(session.isSignedIn, isTrue);
      expect(session.email, 'admin@tarawa.app');
      expect(session.rememberMe, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('login stays usable with the keyboard open at all widths', (
      WidgetTester tester,
    ) async {
      for (final Size size in <Size>[
        const Size(360, 800),
        const Size(393, 852),
        const Size(432, 936),
        const Size(768, 1024),
        const Size(1280, 800),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(TarawaApp(session: DemoSession()));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow at $size with keyboard open',
        );
        expect(find.byType(LoginScreen), findsWidgets);
      }
    });
  });

  group('Splash', () {
    testWidgets('animated splash shows once then leaves to login', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(TarawaApp(session: DemoSession()));
      // First frame: splash is showing its logo entrance.
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppSplashScreen), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(AppSplashScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('signed-in launches skip login after the splash', (
      WidgetTester tester,
    ) async {
      await pumpSignedOut(
        tester,
        session: DemoSession(signedIn: true),
        size: const Size(360, 800),
      );

      expect(find.byType(AppSplashScreen), findsNothing);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
    });
  });

  group('Redesigned visual identity and interactive flows (#43)', () {
    testWidgets(
      'renders frosted background, brand lockup, glass card and actions',
      (WidgetTester tester) async {
        await pumpSignedOut(tester, session: DemoSession());

        expect(find.byType(AuthBackground), findsOneWidget);
        expect(find.byType(BrandLockup), findsOneWidget);
        expect(find.byType(GlassCard), findsOneWidget);
        expect(find.byType(LanguageSelectorPill), findsOneWidget);
        expect(find.byType(GoogleLogoIcon), findsOneWidget);
        expect(find.text('معاً .. لزراعة أكثر أماناً'), findsOneWidget);
        expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
        expect(find.text('الدخول عبر Google'), findsOneWidget);
        expect(find.text('إنشاء حساب جديد'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('forgot password sheet fills demo credentials and signs in', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      final Finder forgotFinder = find.text('نسيت كلمة المرور؟');
      await tester.ensureVisible(forgotFinder);
      await tester.tap(forgotFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('تعبئة بيانات العرض التجريبية'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(submitButton());
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(session.isSignedIn, isTrue);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Google demo sheet signs into dashboard smoothly', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      final Finder googleFinder = find.text('الدخول عبر Google');
      await tester.ensureVisible(googleFinder);
      await tester.tap(googleFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('المتابعة والدخول'));
      await tester.pumpAndSettle();

      expect(session.isSignedIn, isTrue);
      expect(session.email, MockAuthService.demoEmail);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('create demo account registers in memory and logs in', (
      WidgetTester tester,
    ) async {
      final DemoSession session = DemoSession();
      await pumpSignedOut(tester, session: session);

      final Finder signUpFinder = find.text('إنشاء حساب جديد');
      await tester.ensureVisible(signUpFinder);
      await tester.tap(signUpFinder);
      await tester.pumpAndSettle();

      final Finder sheetFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(sheetFields.at(0), 'أحمد المزارع');
      await tester.enterText(sheetFields.at(1), 'farmer@tarawa.app');
      await tester.enterText(sheetFields.at(2), 'secret123');

      await tester.tap(find.text('إنشاء وتعبئة الحساب'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(submitButton());
      await tester.tap(submitButton());
      await tester.pumpAndSettle();

      expect(session.isSignedIn, isTrue);
      expect(session.email, 'farmer@tarawa.app');
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'language pill toggles login copy between Arabic RTL and English LTR',
      (WidgetTester tester) async {
        await pumpSignedOut(tester, session: DemoSession());

        await tester.tap(find.byType(LanguageSelectorPill));
        await tester.pumpAndSettle();
        await tester.tap(find.text('English (Login preview)'));
        await tester.pumpAndSettle();

        expect(find.text('Sign In'), findsWidgets);
        expect(find.text('Continue with Google'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text('Sign In').first)),
          TextDirection.ltr,
        );

        await tester.tap(find.byType(LanguageSelectorPill));
        await tester.pumpAndSettle();
        await tester.tap(find.text('العربية (الافتراضية)'));
        await tester.pumpAndSettle();

        expect(find.text('تسجيل الدخول'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('no overflow at 360, 768 and 1280 with 2.0 text scale', (
      WidgetTester tester,
    ) async {
      for (final Size size in <Size>[
        const Size(360, 800),
        const Size(768, 1024),
        const Size(1280, 800),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: TarawaApp(session: DemoSession()),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow at $size with 2.0 textScale',
        );
        expect(find.byType(LoginScreen), findsOneWidget);
      }
    });
  });
}

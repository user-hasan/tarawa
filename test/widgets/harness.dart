import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarawa/core/theme/app_spacing.dart';
import 'package:tarawa/core/theme/app_theme.dart';

/// Wraps a widget in the real TARAWA theme, Arabic locale and a phone-sized
/// surface. No scroll view is added: vertical overflow must surface as a test
/// failure instead of being silently scrollable.
Widget harness(
  Widget content, {
  TextDirection direction = TextDirection.rtl,
  Locale locale = const Locale('ar'),
  double textScale = 1.0,
  bool reduceMotion = false,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
        viewInsets: viewInsets,
      ),
      child: child!,
    ),
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: content,
          ),
        ),
      ),
    ),
  );
}

/// Sets a 360 x 800 logical-pixel surface for the current test.
void setPhoneSize(WidgetTester tester, {Size size = const Size(360, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

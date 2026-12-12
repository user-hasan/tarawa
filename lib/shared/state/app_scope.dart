import 'package:flutter/widgets.dart';

import 'app_store.dart';

/// Exposes the single [AppStore] to the widget tree (TAR-03).
///
/// Screens read the store with `AppScope.of(context)` and rebuild through
/// `AnimatedBuilder`/`ValueListenableBuilder` when the store notifies.
/// Wrap the app (in `main.dart`, Lead-owned wiring) with:
///
/// ```dart
/// AppScope(store: store, child: MaterialApp(...))
/// ```
class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  /// Returns the nearest [AppStore], asserting that one exists.
  static AppStore of(BuildContext context) {
    final AppScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppScope>();
    assert(
      scope != null,
      'AppScope not found in the widget tree. '
      'Wrap the app with AppScope(store: ..., child: ...).',
    );
    return scope!.notifier!;
  }

  /// Returns the nearest [AppStore], or `null` when absent.
  static AppStore? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
  }
}

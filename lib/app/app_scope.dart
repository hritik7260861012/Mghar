import 'package:flutter/widgets.dart';

import 'app_dependencies.dart';

/// Provides the composition root to the widget tree. Only the dependency
/// container is inherited; individual screens listen to the specific
/// controllers they need.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.dependencies, required super.child});

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context');
    return scope!.dependencies;
  }

  static AppDependencies? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.dependencies;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      oldWidget.dependencies != dependencies;
}

extension AppScopeContext on BuildContext {
  AppDependencies get deps => AppScope.of(this);
}

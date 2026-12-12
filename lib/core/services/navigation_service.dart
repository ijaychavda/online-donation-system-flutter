import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../routes/app_router.dart';

class NavigationService {
  const NavigationService();

  void goTo(String route, {Object? extra}) {
    final context = rootNavigatorKey.currentContext;
    if (context != null) {
      context.go(route, extra: extra);
    }
  }

  void pop() {
    final context = rootNavigatorKey.currentContext;
    if (context != null && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

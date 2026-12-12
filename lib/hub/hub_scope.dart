import 'package:flutter/widgets.dart';

import 'services/hub_store.dart';

class HubScope extends InheritedNotifier<HubStore> {
  const HubScope({
    super.key,
    required HubStore store,
    required super.child,
  }) : super(notifier: store);

  static HubStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HubScope>();
    assert(scope != null, 'HubScope is missing from the widget tree.');
    return scope!.notifier!;
  }

  static HubStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<HubScope>();
    assert(scope != null, 'HubScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}

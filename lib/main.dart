import 'package:flutter/material.dart';

import 'hub/hub_scope.dart';
import 'hub/hub_theme.dart';
import 'hub/screens/auth/hub_login_screen.dart';
import 'hub/screens/auth/hub_splash_screen.dart';
import 'hub/screens/dashboard/dashboard_screen.dart';
import 'hub/services/hub_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DonationHubApp());
}

class DonationHubApp extends StatelessWidget {
  const DonationHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return HubScope(
      store: hubStore,
      child: MaterialApp(
        title: 'Donation Hub',
        debugShowCheckedModeBanner: false,
        theme: HubTheme.light,
        home: const HubGate(),
      ),
    );
  }
}

class HubGate extends StatefulWidget {
  const HubGate({super.key});

  @override
  State<HubGate> createState() => _HubGateState();
}

class _HubGateState extends State<HubGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) HubScope.read(context).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);

    if (store.startupError != null) {
      return HubSplashScreen(
        error: store.startupError,
        onRetry: store.initialize,
      );
    }
    if (!store.isReady) {
      return const HubSplashScreen();
    }
    if (store.currentUser == null) {
      return const HubLoginScreen();
    }
    return const DashboardScreen();
  }
}

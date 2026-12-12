import 'package:flutter/material.dart';

import '../../hub_theme.dart';
import '../../widgets/hub_common.dart';

class HubSplashScreen extends StatefulWidget {
  final String? error;
  final VoidCallback? onRetry;

  const HubSplashScreen({super.key, this.error, this.onRetry});

  @override
  State<HubSplashScreen> createState() => _HubSplashScreenState();
}

class _HubSplashScreenState extends State<HubSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: HubColors.authGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Center(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeOut,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HubLogo(size: 88),
                    const SizedBox(height: 26),
                    const Text(
                      'DONATION HUB',
                      style: TextStyle(
                        color: HubColors.primary,
                        letterSpacing: 3,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      'Doing good,\nin one place.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall
                          ?.copyWith(fontSize: 37, height: 1.14),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Campaigns, contributions, and admin tools in a calmer workspace.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: HubColors.textSecondary,
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (widget.error == null)
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    else ...[
                      Text(
                        'Could not start the workspace.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: HubColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      HubPrimaryButton(
                        label: 'Try again',
                        icon: Icons.refresh_rounded,
                        onPressed: widget.onRetry,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

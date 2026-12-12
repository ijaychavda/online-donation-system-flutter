import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../services/payment/razorpay_service.dart';
import '../../../core/constants/app_routes.dart';

class PaymentStatusScreen extends StatelessWidget {
  const PaymentStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final payment = GoRouterState.of(context).extra as PaymentResult?;
    final success = payment?.success ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Status')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error_outline,
                size: 64,
                color: success ? Colors.green : Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                payment?.message ?? 'Payment status unavailable',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

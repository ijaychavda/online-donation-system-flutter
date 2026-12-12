import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Support')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('We are here to help', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Email: ${AppStrings.supportEmail}'),
            Text('Phone: ${AppStrings.supportPhone}'),
            const SizedBox(height: 16),
            const Text('Support hours: 9am - 6pm IST (Mon-Sat)'),
          ],
        ),
      ),
    );
  }
}

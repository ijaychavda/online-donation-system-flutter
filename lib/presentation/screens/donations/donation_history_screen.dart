import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../presentation/providers/donation_providers.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../widgets/empty_state.dart';

class DonationHistoryScreen extends ConsumerWidget {
  const DonationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).value;
    if (auth == null) {
      return const Center(child: Text('Please login to view donations.'));
    }
    final donationsAsync = ref.watch(donationsForUserProvider(auth.uid));
    return Scaffold(
      appBar: AppBar(title: const Text('Donation History')),
      body: donationsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No donations yet',
              subtitle: 'Your donations will appear here after your first contribution.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final donation = items[index];
              return Card(
                child: ListTile(
                  title: Text(Formatters.currency(donation.amount)),
                  subtitle: Text('Receipt: ${donation.receiptNumber}'),
                  trailing: Text(donation.paymentStatus.name),
                ),
              );
            },
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      ),
    );
  }
}

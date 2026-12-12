import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/providers/donation_providers.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../utils/formatters.dart';

class ManageDonationsScreen extends ConsumerWidget {
  const ManageDonationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donationsAsync = ref.watch(allDonationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Donations')),
      body: donationsAsync.when(
        data: (items) {
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final donation = items[index];
              return ListTile(
                title: Text(Formatters.currency(donation.amount)),
                subtitle: Text('Campaign: ${donation.campaignId}'),
                trailing: Text(donation.paymentStatus.name),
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

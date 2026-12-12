import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_donation_card.dart';
import '../../widgets/hub_drawer.dart';

class AdminPaymentHistoryScreen extends StatefulWidget {
  const AdminPaymentHistoryScreen({super.key});

  @override
  State<AdminPaymentHistoryScreen> createState() =>
      _AdminPaymentHistoryScreenState();
}

class _AdminPaymentHistoryScreenState extends State<AdminPaymentHistoryScreen> {
  final _search = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final current = store.currentUser;
    if (current?.isAdmin != true) {
      return Scaffold(
        appBar: const HubPageAppBar(
          title: 'Payment history',
          showMenu: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can review all platform payments.',
            action: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    final methods = <String>['All'];
    for (final method in store.paymentMethods) {
      if (!methods.contains(method.label)) methods.add(method.label);
    }

    final query = _search.text.trim().toLowerCase();
    final filtered = store.donations.where((donation) {
      final methodLabel = hubMethodLabel(donation.method);
      final filterMatch = _filter == 'All' || methodLabel == _filter;
      final queryMatch = query.isEmpty ||
          donation.donorName.toLowerCase().contains(query) ||
          donation.donorEmail.toLowerCase().contains(query) ||
          donation.campaignTitle.toLowerCase().contains(query) ||
          methodLabel.toLowerCase().contains(query) ||
          donation.reference.toLowerCase().contains(query);
      return filterMatch && queryMatch;
    }).toList();

    final upiCount =
        store.donations.where((donation) => donation.method == 'upi').length;
    final cardCount =
        store.donations.where((donation) => donation.method == 'card').length;
    final collected = store.donations
        .fold<double>(0, (sum, donation) => sum + donation.amount);

    return Scaffold(
      drawer: const HubDrawer(current: 'Payment history'),
      appBar: HubPageAppBar(
        title: 'Payment history',
        actions: [
          IconButton(
            tooltip: 'Refresh payments',
            onPressed:
                store.isRefreshing ? null : () => store.refreshWorkspace(),
            icon: const Icon(Icons.refresh_rounded, size: 25),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: HubColors.primary,
        backgroundColor: HubColors.cardRaised,
        onRefresh: store.refreshWorkspace,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: HubMetricCard(
                        value: '${store.donations.length}',
                        label: 'Total payments',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HubMetricCard(value: '$upiCount', label: 'UPI'),
                    ),
                    SizedBox(
                      width: width,
                      child: HubMetricCard(value: '$cardCount', label: 'Card'),
                    ),
                    SizedBox(
                      width: width,
                      child: HubMetricCard(
                        value: HubFormat.inr(collected),
                        label: 'Collected',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by donor, email, campaign, or payment method',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 13),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var index = 0; index < methods.length; index++) ...[
                    HubFilterChip(
                      label: methods[index],
                      selected: _filter == methods[index],
                      onTap: () => setState(() => _filter = methods[index]),
                    ),
                    if (index != methods.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text(
                  'Payment records',
                  style: TextStyle(
                    color: HubColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${filtered.length} shown',
                  style: const TextStyle(
                    color: HubColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              HubEmptyPanel(
                icon: Icons.receipt_long_outlined,
                title: 'No payments found',
                message:
                    'No payments matched the selected filters yet. Donations will appear here as soon as they are made.',
                action: TextButton(
                  onPressed: () {
                    _search.clear();
                    setState(() => _filter = 'All');
                  },
                  child: const Text('Reset filters'),
                ),
              )
            else
              ...filtered.map(
                (donation) => Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: HubDonationCard(
                    donation: donation,
                    showDonor: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

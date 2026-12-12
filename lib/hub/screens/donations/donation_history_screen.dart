import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_donation_card.dart';
import '../../widgets/hub_drawer.dart';

class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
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
    final user = store.currentUser;
    final methods = <String>['All'];
    for (final method in store.paymentMethods) {
      if (!methods.contains(method.label)) methods.add(method.label);
    }

    final query = _search.text.trim().toLowerCase();
    final donations = store.myDonations.where((donation) {
      final methodLabel = hubMethodLabel(donation.method);
      final filterMatch = _filter == 'All' || methodLabel == _filter;
      final queryMatch = query.isEmpty ||
          donation.campaignTitle.toLowerCase().contains(query) ||
          methodLabel.toLowerCase().contains(query) ||
          (donation.message ?? '').toLowerCase().contains(query) ||
          donation.reference.toLowerCase().contains(query);
      return filterMatch && queryMatch;
    }).toList();
    final campaignsSupported =
        store.myDonations.map((donation) => donation.campaignId).toSet().length;

    return Scaffold(
      drawer: const HubDrawer(current: 'Donation history'),
      appBar: HubPageAppBar(
        title: 'Donation history',
        actions: [
          IconButton(
            tooltip: 'Refresh history',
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
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: HubColors.heroGradient,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: HubColors.goldAlpha(0.15)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GIVING SUMMARY',
                    style: TextStyle(
                      color: HubColors.primary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your giving, at a glance',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'A quick look at the contributions recorded on this device.',
                    style: TextStyle(
                      color: HubColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryTile(
                          value: HubFormat.inr(store.myDonationTotal),
                          label: 'Total donated',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _SummaryTile(
                          value: '${store.myDonations.length}',
                          label: 'Donations',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _SummaryTile(
                          value: '$campaignsSupported',
                          label: 'Causes',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 19),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by campaign, message, or payment method',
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
                  'Recent donations',
                  style: TextStyle(
                    color: HubColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${donations.length} records',
                  style: const TextStyle(
                    color: HubColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (user?.isAdmin == true)
              const HubInfoBanner(
                title: 'Admin account',
                message:
                    'Admin accounts do not have donor payment history. Use Payment History to review all platform payments.',
                icon: Icons.admin_panel_settings_rounded,
              )
            else if (donations.isEmpty)
              HubEmptyPanel(
                icon: Icons.volunteer_activism_outlined,
                title: store.myDonations.isEmpty
                    ? 'No donations yet'
                    : 'No matching donations',
                message: store.myDonations.isEmpty
                    ? 'Open a campaign and make your first contribution.'
                    : 'No donations matched your current search or filter.',
                action: TextButton(
                  onPressed: () {
                    _search.clear();
                    setState(() => _filter = 'All');
                  },
                  child: const Text('Reset filters'),
                ),
              )
            else
              ...donations.map(
                (donation) => Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: HubDonationCard(donation: donation),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String value;
  final String label;

  const _SummaryTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HubColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 16,
                  color: HubColors.textPrimary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: HubColors.textMuted,
              fontSize: 10.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

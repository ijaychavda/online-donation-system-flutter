import 'package:flutter/material.dart';

import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../widgets/hub_campaign_card.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';
import 'campaign_detail_screen.dart';
import 'campaign_form_screen.dart';

class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen({super.key});

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  final _search = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    const categoryOrder = [
      'Healthcare',
      'Education',
      'Food',
      'Community',
      'Animal Welfare',
      'Environment',
      'Other',
    ];
    final available =
        store.campaigns.map((campaign) => campaign.category).toSet();
    final categories = <String>[
      'All',
      ...categoryOrder.where(available.contains),
      ...available.where((category) => !categoryOrder.contains(category)),
    ];
    final selectedCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'All';

    final query = _search.text.trim().toLowerCase();
    final filtered = store.campaigns.where((campaign) {
      final categoryMatch = selectedCategory == 'All' ||
          campaign.category.toLowerCase() == selectedCategory.toLowerCase();
      final queryMatch = query.isEmpty ||
          campaign.title.toLowerCase().contains(query) ||
          campaign.shortDescription.toLowerCase().contains(query) ||
          campaign.category.toLowerCase().contains(query);
      return categoryMatch && queryMatch;
    }).toList();

    return Scaffold(
      drawer: const HubDrawer(current: 'Campaigns'),
      appBar: HubPageAppBar(
        title: 'Campaigns',
        actions: [
          IconButton(
            tooltip: 'Refresh campaigns',
            onPressed:
                store.isRefreshing ? null : () => store.refreshWorkspace(),
            icon: const Icon(Icons.refresh_rounded, size: 25),
          ),
        ],
      ),
      floatingActionButton: store.currentUser?.isAdmin == true
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              backgroundColor: HubColors.primary,
              foregroundColor: HubColors.ink,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Add campaign',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: RefreshIndicator(
        color: HubColors.primary,
        backgroundColor: HubColors.cardRaised,
        onRefresh: store.refreshWorkspace,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
          children: [
            HubFrostedPanel(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discover causes',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Browse active campaigns, filter by category, and open the causes that matter most.',
                    style: TextStyle(
                      color: HubColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search campaigns',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var index = 0;
                            index < categories.length;
                            index++) ...[
                          HubFilterChip(
                            label: categories[index],
                            selected: selectedCategory == categories[index],
                            icon: selectedCategory == categories[index] &&
                                    categories[index] == 'All'
                                ? Icons.check_rounded
                                : null,
                            onTap: () => setState(
                              () => _selectedCategory = categories[index],
                            ),
                          ),
                          if (index != categories.length - 1)
                            const SizedBox(width: 9),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '${filtered.length} ${filtered.length == 1 ? 'campaign' : 'campaigns'} found',
              style: const TextStyle(
                color: HubColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 13),
            if (filtered.isEmpty)
              HubEmptyPanel(
                icon: Icons.search_off_rounded,
                title: 'No campaigns found',
                message:
                    'No campaigns matched your current search or filter. Try another cause.',
                action: TextButton(
                  onPressed: () {
                    _search.clear();
                    setState(() => _selectedCategory = 'All');
                  },
                  child: const Text('Reset filters'),
                ),
              )
            else
              ...filtered.map(
                (campaign) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: HubCampaignCard(
                    campaign: campaign,
                    onTap: () => Navigator.of(context).push(
                      hubRoute(
                        CampaignDetailScreen(campaignId: campaign.id),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context) async {
    await Navigator.of(context).push(
      hubRoute(const CampaignFormScreen()),
    );
  }
}

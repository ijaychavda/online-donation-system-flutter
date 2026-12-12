import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../config/providers.dart';
import '../../../models/campaign.dart';
import '../../../utils/validators.dart';
import '../../../utils/ui_helpers.dart';
import '../../../widgets/primary_button.dart';

class EditCampaignScreen extends ConsumerStatefulWidget {
  const EditCampaignScreen({super.key});

  @override
  ConsumerState<EditCampaignScreen> createState() => _EditCampaignScreenState();
}

class _EditCampaignScreenState extends ConsumerState<EditCampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _short = TextEditingController();
  final _full = TextEditingController();
  final _target = TextEditingController();
  CampaignCategory _category = CampaignCategory.other;
  bool _urgent = false;
  bool _featured = false;

  @override
  void dispose() {
    _title.dispose();
    _short.dispose();
    _full.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = GoRouterState.of(context).extra as Campaign?;
    if (existing != null && _title.text.isEmpty) {
      _title.text = existing.title;
      _short.text = existing.shortDescription;
      _full.text = existing.fullDescription;
      _target.text = existing.targetAmount.toString();
      _category = existing.category;
      _urgent = existing.urgent;
      _featured = existing.featured;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'Create Campaign' : 'Edit Campaign'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => Validators.requiredField(value, fieldName: 'Title'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _short,
                decoration: const InputDecoration(labelText: 'Short description'),
                validator: (value) => Validators.requiredField(value, fieldName: 'Short description'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _full,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Full description'),
                validator: (value) => Validators.requiredField(value, fieldName: 'Full description'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CampaignCategory>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final category in CampaignCategory.values)
                    DropdownMenuItem(value: category, child: Text(category.name)),
                ],
                onChanged: (value) => setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target amount'),
                validator: Validators.amount,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _featured,
                onChanged: (value) => setState(() => _featured = value),
                title: const Text('Featured campaign'),
              ),
              SwitchListTile(
                value: _urgent,
                onChanged: (value) => setState(() => _urgent = value),
                title: const Text('Mark as urgent'),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: existing == null ? 'Create campaign' : 'Save changes',
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final now = DateTime.now();
                  final campaign = Campaign(
                    id: existing?.id ?? const Uuid().v4(),
                    title: _title.text.trim(),
                    shortDescription: _short.text.trim(),
                    fullDescription: _full.text.trim(),
                    category: _category,
                    targetAmount: double.parse(_target.text.trim()),
                    raisedAmount: existing?.raisedAmount ?? 0,
                    donorCount: existing?.donorCount ?? 0,
                    startDate: existing?.startDate ?? now,
                    endDate: existing?.endDate ?? now.add(const Duration(days: 30)),
                    coverImage: existing?.coverImage ?? '',
                    galleryImages: existing?.galleryImages ?? const [],
                    organizerName: existing?.organizerName ?? 'Admin',
                    organizerContact: existing?.organizerContact ?? '',
                    beneficiaryName: existing?.beneficiaryName ?? 'Beneficiary',
                    beneficiaryStory: existing?.beneficiaryStory ?? '',
                    location: existing?.location ?? 'India',
                    documents: existing?.documents ?? const [],
                    status: existing?.status ?? CampaignStatus.active,
                    featured: _featured,
                    urgent: _urgent,
                    createdAt: existing?.createdAt ?? now,
                    updatedAt: now,
                  );
                  if (existing == null) {
                    await ref.read(campaignRepositoryProvider).createCampaign(campaign);
                  } else {
                    await ref.read(campaignRepositoryProvider).updateCampaign(campaign);
                  }
                  if (!mounted) return;
                  UiHelpers.showSnack(context, 'Campaign saved');
                  context.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

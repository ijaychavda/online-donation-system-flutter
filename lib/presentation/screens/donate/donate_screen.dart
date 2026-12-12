import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/providers.dart';
import '../../../presentation/providers/campaign_providers.dart';
import '../../../presentation/providers/donation_providers.dart';
import '../../../utils/validators.dart';
import '../../../utils/ui_helpers.dart';
import '../../../widgets/loading_state.dart';
import '../../../widgets/error_state.dart';
import '../../../widgets/primary_button.dart';
import '../../../core/constants/app_routes.dart';

class DonateScreen extends ConsumerStatefulWidget {
  final String campaignId;

  const DonateScreen({super.key, required this.campaignId});

  @override
  ConsumerState<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends ConsumerState<DonateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _message = TextEditingController();
  bool _anonymous = false;

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final campaign = ref.read(campaignByIdProvider(widget.campaignId)).value;
    final auth = ref.read(authStateProvider).value;
    final profile = ref.read(userProfileProvider).value;
    if (campaign == null || auth == null || profile == null) {
      UiHelpers.showSnack(context, 'Unable to load user or campaign');
      return;
    }

    final input = DonationInput(
      donorName: profile.fullName,
      donorEmail: profile.email,
      donorPhone: profile.phone,
      amount: double.parse(_amount.text.trim()),
      isAnonymous: _anonymous,
      donorMessage: _message.text.trim().isEmpty ? null : _message.text.trim(),
    );

    final payment = await ref.read(donateControllerProvider.notifier).donate(
          campaign: campaign,
          input: input,
          userId: auth.uid,
        );

    if (!mounted) return;
    context.push(AppRoutes.paymentStatus, extra: payment);
  }

  @override
  Widget build(BuildContext context) {
    final campaignAsync = ref.watch(campaignByIdProvider(widget.campaignId));
    final donateState = ref.watch(donateControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Donate')),
      body: campaignAsync.when(
        data: (campaign) {
          if (campaign == null) {
            return const ErrorState(message: 'Campaign not found');
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(campaign.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final amount in [500, 1000, 2500, 5000])
                          ChoiceChip(
                            label: Text('₹$amount'),
                            selected: _amount.text == amount.toString(),
                            onSelected: (_) => setState(() => _amount.text = amount.toString()),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Custom amount'),
                      validator: Validators.amount,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _message,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Message (optional)'),
                    ),
                    SwitchListTile(
                      value: _anonymous,
                      onChanged: (value) => setState(() => _anonymous = value),
                      title: const Text('Donate anonymously'),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Proceed to pay',
                      isLoading: donateState.isLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, _) => ErrorState(message: error.toString()),
      ),
    );
  }
}

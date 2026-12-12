import 'package:flutter/material.dart';

import '../../hub_payment_config.dart';
import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';
import '../../widgets/hub_drawer.dart';

class AdminPaymentMethodsScreen extends StatelessWidget {
  const AdminPaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final current = store.currentUser;
    if (current?.isAdmin != true) {
      return Scaffold(
        appBar: const HubPageAppBar(title: 'Payment methods', showMenu: false),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: HubEmptyPanel(
            icon: Icons.lock_outline_rounded,
            title: 'Admin access required',
            message: 'Only an admin can manage payment methods.',
            action: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    final methods = store.paymentMethods;
    final active = methods.where((method) => method.enabled).length;
    final inactive = methods.length - active;
    final scanMethods = methods.where((method) => method.id == 'scan').toList();
    final payoutUpi = scanMethods.isEmpty
        ? HubPaymentConfig.defaultMerchantUpi
        : HubPaymentConfig.normalizeUpi(
            scanMethods.first.merchantUpiId ??
                HubPaymentConfig.defaultMerchantUpi,
          );

    return Scaffold(
      drawer: const HubDrawer(current: 'Payment methods'),
      appBar: HubPageAppBar(
        title: 'Payment methods',
        actions: [
          IconButton(
            tooltip: 'Refresh',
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
                        value: '${methods.length}',
                        label: 'Total methods',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HubMetricCard(
                        value: '$active',
                        label: 'Active',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HubMetricCard(
                        value: '$inactive',
                        label: 'Inactive',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            const HubInfoBanner(
              title: 'Donor checkout',
              message:
                  'Disabled payment methods, including Scan & Pay QR, disappear from the donor payment form immediately, but old payment history remains visible.',
              icon: Icons.info_outline_rounded,
              color: HubColors.primary,
            ),
            const SizedBox(height: 12),
            HubInfoBanner(
              title: 'Payout UPI',
              message:
                  'Scan & Pay currently uses $payoutUpi. A UPI app needs the bank handle linked to 8140999335, so use Edit payout UPI if yours is @ybl, @okaxis, @paytm, or another handle.',
              icon: Icons.qr_code_rounded,
              color: HubColors.gold,
            ),
            const SizedBox(height: 18),
            ...methods.map(
              (method) => Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: _PaymentMethodCard(method: method),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final HubPaymentMethod method;

  const _PaymentMethodCard({required this.method});

  @override
  Widget build(BuildContext context) {
    final store = HubScope.read(context);
    return HubFrostedPanel(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HubIconBox(icon: _icon, color: _color, size: 47, iconSize: 23),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.label,
                      style: const TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      method.enabled
                          ? 'Active for donors'
                          : 'Hidden from the donor form',
                      style: const TextStyle(
                        color: HubColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              HubPill(
                label: method.enabled ? 'ACTIVE' : 'INACTIVE',
                color: method.enabled ? HubColors.mint : HubColors.textMuted,
                background: method.enabled
                    ? HubColors.mint.withValues(alpha: 0.09)
                    : HubColors.cardSoft,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            method.description,
            style: const TextStyle(
              color: HubColors.textSecondary,
              fontSize: 12.8,
              height: 1.48,
            ),
          ),
          if ((method.merchantUpiId ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payout mobile: ${HubPaymentConfig.mobileFromUpi(method.merchantUpiId!)}',
                        style: const TextStyle(
                          color: HubColors.textMuted,
                          fontSize: 11.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        HubPaymentConfig.normalizeUpi(method.merchantUpiId!),
                        style: const TextStyle(
                          color: HubColors.textPrimary,
                          fontSize: 12.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _editUpi(context),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text(
                    'Edit',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          const Divider(),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable this payment method',
                      style: TextStyle(
                        color: HubColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Users can select this option while donating.',
                      style: TextStyle(
                        color: HubColors.textSecondary,
                        fontSize: 12.3,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: method.enabled,
                onChanged: (value) async {
                  final error = await store.savePaymentMethod(
                    method.copyWith(enabled: value),
                  );
                  if (error != null && context.mounted) {
                    showHubSnack(context, error, error: true);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editUpi(BuildContext context) async {
    final current = HubPaymentConfig.normalizeUpi(
      method.merchantUpiId ?? HubPaymentConfig.defaultMerchantUpi,
    );
    final controller = TextEditingController(text: current);
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Payout UPI'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Merchant UPI ID',
                  hintText: '8140999335@ybl',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: (value) {
                  final normalized = HubPaymentConfig.normalizeUpi(value ?? '');
                  if (!HubPaymentConfig.isValidUpi(normalized)) {
                    return 'Enter a valid UPI ID linked to 8140999335';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'Use the UPI handle shown in your payment app, for example 8140999335@ybl, 8140999335@okaxis, or 8140999335@paytm. This changes both UPI and Scan & Pay.',
                style: TextStyle(
                  color: HubColors.textSecondary,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(controller.text);
              }
            },
            child: const Text('Save UPI'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !context.mounted) return;

    final normalized = HubPaymentConfig.normalizeUpi(value);
    final store = HubScope.read(context);
    var error = await store.savePaymentMethod(
      method.copyWith(merchantUpiId: normalized),
    );
    if (error == null && (method.id == 'upi' || method.id == 'scan')) {
      final siblingId = method.id == 'upi' ? 'scan' : 'upi';
      final siblings =
          store.paymentMethods.where((item) => item.id == siblingId).toList();
      if (siblings.isNotEmpty) {
        error = await store.savePaymentMethod(
          siblings.first.copyWith(merchantUpiId: normalized),
        );
      }
    }
    if (!context.mounted) return;
    if (error != null) {
      showHubSnack(context, error, error: true);
      return;
    }
    showHubSnack(context, 'Payout UPI updated to $normalized');
  }

  IconData get _icon {
    switch (method.id) {
      case 'upi':
        return Icons.account_balance_wallet_outlined;
      case 'scan':
        return Icons.qr_code_scanner_rounded;
      case 'card':
        return Icons.credit_card_rounded;
      case 'netbanking':
        return Icons.account_balance_rounded;
      case 'wallet':
        return Icons.wallet_rounded;
      default:
        return Icons.payments_outlined;
    }
  }

  Color get _color {
    switch (method.id) {
      case 'upi':
        return HubColors.primary;
      case 'scan':
        return HubColors.mint;
      case 'card':
        return HubColors.gold;
      case 'netbanking':
        return HubColors.primary;
      case 'wallet':
        return HubColors.mint;
      default:
        return HubColors.primary;
    }
  }
}

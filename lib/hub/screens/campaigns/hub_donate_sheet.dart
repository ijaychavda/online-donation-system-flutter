import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../hub_payment_config.dart';
import '../../hub_scope.dart';
import '../../hub_theme.dart';
import '../../hub_utils.dart';
import '../../models.dart';
import '../../widgets/hub_common.dart';

class HubDonateSheet extends StatefulWidget {
  final HubCampaign campaign;

  const HubDonateSheet({super.key, required this.campaign});

  @override
  State<HubDonateSheet> createState() => _HubDonateSheetState();
}

class _HubDonateSheetState extends State<HubDonateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _upiId = TextEditingController();
  final _message = TextEditingController();
  final _cardNumber = TextEditingController();
  final _cardExpiry = TextEditingController();
  final _cardCvv = TextEditingController();
  final _walletMobile = TextEditingController();

  String? _method;
  String _bank = 'HDFC Bank';
  String _wallet = 'Amazon Pay';
  bool _anonymous = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final methods = HubScope.read(context).activePaymentMethods;
    _method = methods.isEmpty ? null : methods.first.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    _upiId.dispose();
    _message.dispose();
    _cardNumber.dispose();
    _cardExpiry.dispose();
    _cardCvv.dispose();
    _walletMobile.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_method == null) return;
    final store = HubScope.read(context);
    final user = store.currentUser;
    if (user == null) {
      showHubSnack(context, 'Sign in to make a donation.', error: true);
      return;
    }
    if (user.isAdmin) {
      showHubSnack(context, 'Admin accounts cannot make donations.',
          error: true);
      return;
    }

    final methods = store.activePaymentMethods
        .where((method) => method.id == _method)
        .toList();
    if (methods.isEmpty) {
      showHubSnack(context, 'That payment method is currently unavailable.',
          error: true);
      return;
    }
    final method = methods.first;
    final amount = double.tryParse(_amount.text.trim()) ?? 0;

    String? reference;
    String? qrToken;
    if (_method == 'scan') {
      final merchantUpi = HubPaymentConfig.normalizeUpi(
        method.merchantUpiId ?? HubPaymentConfig.defaultMerchantUpi,
      );
      final payment = await showDialog<({String reference, String token})>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _ScanPayDialog(
          amount: amount,
          merchantUpi: merchantUpi,
          campaignTitle: widget.campaign.title,
        ),
      );
      if (payment == null) return;
      reference = payment.reference;
      qrToken = payment.token;
    }

    setState(() => _submitting = true);
    final draft = DonationDraft(
      campaign: widget.campaign,
      amount: amount,
      method: _method!,
      message: _message.text,
      isAnonymous: _anonymous,
      upiId: _method == 'upi' ? _upiId.text.trim() : null,
      merchantUpi: _method == 'upi' || _method == 'scan'
          ? HubPaymentConfig.normalizeUpi(
              method.merchantUpiId ?? HubPaymentConfig.defaultMerchantUpi,
            )
          : null,
      bankName: _method == 'netbanking' ? _bank : null,
      walletProvider: _method == 'wallet' ? _wallet : null,
      qrToken: qrToken,
      channel: _method == 'scan'
          ? 'UPI QR'
          : _method == 'upi'
              ? 'UPI'
              : _method == 'card'
                  ? 'Card'
                  : _method == 'netbanking'
                      ? 'Net Banking'
                      : 'Wallet',
      reference: reference,
    );
    final result = await store.makeDonation(draft);
    if (!mounted) return;
    if (result.error != null) {
      setState(() => _submitting = false);
      showHubSnack(context, result.error!, error: true);
      return;
    }
    Navigator.of(context).pop(result.donation);
  }

  @override
  Widget build(BuildContext context) {
    final store = HubScope.of(context);
    final methods = store.activePaymentMethods;
    if (methods.isNotEmpty && !methods.any((method) => method.id == _method)) {
      _method = methods.first.id;
    }

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFBFCFA)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          border: Border(
            top: BorderSide(color: HubColors.border),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: HubColors.goldAlpha(0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 19),
                  const Text(
                    'SECURE CONTRIBUTION',
                    style: TextStyle(
                      color: HubColors.primary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Donate to ${widget.campaign.title}',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontSize: 25),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'A secure, locally recorded contribution.',
                    style: TextStyle(
                      color: HubColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (methods.isEmpty) ...[
                    const HubInfoBanner(
                      title: 'Donations are temporarily unavailable',
                      message:
                          'The admin has disabled all payment methods. Please check back later.',
                      icon: Icons.payments_outlined,
                      color: HubColors.coral,
                    ),
                    const SizedBox(height: 18),
                  ] else ...[
                    TextFormField(
                      controller: _amount,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9.]'),
                        ),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Amount (INR)',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (value) {
                        final amount = double.tryParse(value?.trim() ?? '');
                        if (amount == null || amount <= 0) {
                          return 'Enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 13),
                    DropdownButtonFormField<String>(
                      initialValue: _method,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Payment method',
                        prefixIcon: Icon(Icons.account_balance_wallet_rounded),
                      ),
                      dropdownColor: HubColors.cardRaised,
                      items: methods
                          .map(
                            (method) => DropdownMenuItem<String>(
                              value: method.id,
                              child: Text(
                                method.label,
                                style: const TextStyle(
                                  color: HubColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _method = value),
                    ),
                    const SizedBox(height: 13),
                    if (_method == 'upi')
                      TextFormField(
                        controller: _upiId,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'UPI ID',
                          hintText: 'name@bank',
                          prefixIcon: Icon(Icons.alternate_email_rounded),
                        ),
                        validator: (value) {
                          final upi = value?.trim() ?? '';
                          if (!RegExp(r'^[\w.\-]{2,}@[a-zA-Z]{2,}$')
                              .hasMatch(upi)) {
                            return 'Enter a valid UPI ID';
                          }
                          return null;
                        },
                      ),
                    if (_method == 'scan')
                      const HubInfoBanner(
                        title: 'Scan & Pay',
                        message:
                            'Generate a secure QR, pay from any UPI app, then add the payment reference.',
                        icon: Icons.qr_code_scanner_rounded,
                        color: HubColors.mint,
                      ),
                    if (_method == 'card') ...[
                      TextFormField(
                        controller: _cardNumber,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Card number',
                          hintText: '1234 5678 9012 3456',
                          prefixIcon: Icon(Icons.credit_card_rounded),
                        ),
                        validator: (value) {
                          if ((value?.trim().length ?? 0) != 16) {
                            return 'Enter a valid 16-digit card number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cardExpiry,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9/]')),
                                LengthLimitingTextInputFormatter(5),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Expiry',
                                hintText: 'MM/YY',
                              ),
                              validator: (value) {
                                if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$')
                                    .hasMatch(value?.trim() ?? '')) {
                                  return 'MM/YY';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _cardCvv,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'CVV',
                              ),
                              validator: (value) {
                                if ((value?.trim().length ?? 0) != 3) {
                                  return '3 digits';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Card details are validated locally for this workspace and are never stored.',
                        style: TextStyle(
                          color: HubColors.textMuted,
                          fontSize: 11.3,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (_method == 'netbanking')
                      DropdownButtonFormField<String>(
                        initialValue: _bank,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Bank',
                          prefixIcon: Icon(Icons.account_balance_rounded),
                        ),
                        dropdownColor: HubColors.cardRaised,
                        items: const [
                          'HDFC Bank',
                          'ICICI Bank',
                          'State Bank of India',
                          'Axis Bank',
                          'Kotak Mahindra Bank',
                        ]
                            .map(
                              (bank) => DropdownMenuItem<String>(
                                value: bank,
                                child: Text(bank),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _bank = value);
                        },
                      ),
                    if (_method == 'wallet') ...[
                      DropdownButtonFormField<String>(
                        initialValue: _wallet,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Wallet',
                          prefixIcon: Icon(Icons.wallet_rounded),
                        ),
                        dropdownColor: HubColors.cardRaised,
                        items: const [
                          'Amazon Pay',
                          'PhonePe',
                          'Google Pay',
                          'Paytm',
                        ]
                            .map(
                              (wallet) => DropdownMenuItem<String>(
                                value: wallet,
                                child: Text(wallet),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _wallet = value);
                        },
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _walletMobile,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Wallet mobile number',
                          prefixIcon: Icon(Icons.phone_android_rounded),
                        ),
                        validator: (value) {
                          if (!RegExp(r'^[0-9]{10}$')
                              .hasMatch(value?.trim() ?? '')) {
                            return 'Enter a valid wallet mobile number.';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 13),
                    TextFormField(
                      controller: _message,
                      maxLines: 3,
                      maxLength: 180,
                      decoration: const InputDecoration(
                        labelText: 'Support message',
                        alignLabelWithHint: true,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 5),
                      decoration: BoxDecoration(
                        color: HubColors.cardSoft,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: HubColors.goldAlpha(0.08)),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Donate anonymously',
                              style: TextStyle(
                                color: HubColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: _anonymous,
                            onChanged: (value) =>
                                setState(() => _anonymous = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    HubPrimaryButton(
                      label: 'Confirm payment',
                      icon: Icons.favorite_rounded,
                      loading: _submitting,
                      onPressed: _submitting ? null : _confirm,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanPayDialog extends StatefulWidget {
  final double amount;
  final String merchantUpi;
  final String campaignTitle;

  const _ScanPayDialog({
    required this.amount,
    required this.merchantUpi,
    required this.campaignTitle,
  });

  @override
  State<_ScanPayDialog> createState() => _ScanPayDialogState();
}

class _ScanPayDialogState extends State<_ScanPayDialog> {
  final _reference = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final String _token =
      'DHSCANPAY${DateTime.now().millisecondsSinceEpoch}';

  String get _upiId => HubPaymentConfig.normalizeUpi(widget.merchantUpi);

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _copyUpi() async {
    await Clipboard.setData(ClipboardData(text: _upiId));
    if (!mounted) return;
    showHubSnack(context, 'UPI ID $_upiId copied');
  }

  Future<void> _openUpiApp() async {
    final uri = Uri.tryParse(
      HubPaymentConfig.buildUpiUri(
        merchantUpi: widget.merchantUpi,
        amount: widget.amount,
        campaignTitle: widget.campaignTitle,
        transactionRef: _token,
      ),
    );
    if (uri == null) {
      showHubSnack(
        context,
        'Could not create the UPI payment link.',
        error: true,
      );
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        showHubSnack(
          context,
          'No UPI app is installed on this device.',
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;
      showHubSnack(
        context,
        'No UPI app is installed on this device.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final qrData = HubPaymentConfig.buildUpiUri(
      merchantUpi: widget.merchantUpi,
      amount: widget.amount,
      campaignTitle: widget.campaignTitle,
      transactionRef: _token,
    );
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: HubIconBox(
                  icon: Icons.qr_code_scanner_rounded,
                  color: HubColors.primary,
                  size: 56,
                  iconSize: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Confirm QR payment',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Scan this UPI QR for ${HubFormat.inr(widget.amount)} from any payment app, then add the UTR reference below.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: HubColors.textSecondary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 17),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: HubColors.border),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 190,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF0B1520),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF0B1520),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: HubColors.cardSoft,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: HubColors.goldAlpha(0.08)),
                ),
                child: Column(
                  children: [
                    const HubDetailRow(
                      label: 'Merchant',
                      value: 'Donation Hub',
                      strong: true,
                    ),
                    HubDetailRow(
                      label: 'Mobile',
                      value: HubPaymentConfig.mobileFromUpi(_upiId),
                    ),
                    HubDetailRow(
                      label: 'UPI ID',
                      value: _upiId,
                    ),
                    const HubDetailRow(
                      label: 'Channel',
                      value: 'UPI QR',
                    ),
                    HubDetailRow(
                      label: 'Campaign',
                      value: widget.campaignTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyUpi,
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text(
                        'Copy UPI',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openUpiApp,
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text(
                        'Open app',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _reference,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(30),
                ],
                decoration: const InputDecoration(
                  labelText: 'UPI UTR / payment reference',
                  prefixIcon: Icon(Icons.numbers_rounded),
                  errorMaxLines: 2,
                ),
                validator: (value) {
                  final reference = value?.trim() ?? '';
                  if (!RegExp(r'^[A-Za-z0-9]{6,30}$').hasMatch(reference)) {
                    return 'Enter a valid 6-30 character UTR';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 17),
              HubPrimaryButton(
                label: 'Confirm QR payment',
                icon: Icons.check_circle_rounded,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.of(context).pop(
                    (reference: _reference.text.trim(), token: _token),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/constants/app_strings.dart';

class PaymentResult {
  final bool success;
  final String message;
  final String? transactionId;

  const PaymentResult({
    required this.success,
    required this.message,
    this.transactionId,
  });
}

class RazorpayService {
  static const String keyId = 'RAZORPAY_KEY_ID_HERE';

  final Razorpay _razorpay = Razorpay();

  Future<PaymentResult> startPayment({
    required int amountInPaise,
    required String name,
    required String description,
    required String email,
    required String contact,
    String currency = 'INR',
  }) async {
    if (keyId.trim().isEmpty || keyId.contains('HERE')) {
      return const PaymentResult(
        success: false,
        message: 'Razorpay key not configured. Update keyId in RazorpayService.',
      );
    }

    final completer = Completer<PaymentResult>();

    void successHandler(PaymentSuccessResponse response) {
      if (!completer.isCompleted) {
        completer.complete(PaymentResult(
          success: true,
          message: AppStrings.donationSuccessTitle,
          transactionId: response.paymentId,
        ));
      }
      _razorpay.clear();
    }

    void errorHandler(PaymentFailureResponse response) {
      if (!completer.isCompleted) {
        completer.complete(PaymentResult(
          success: false,
          message: response.message ?? AppStrings.donationFailedTitle,
        ));
      }
      _razorpay.clear();
    }

    void externalWalletHandler(ExternalWalletResponse response) {
      if (!completer.isCompleted) {
        completer.complete(PaymentResult(
          success: false,
          message: 'External wallet selected: ${response.walletName}',
        ));
      }
      _razorpay.clear();
    }

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, successHandler);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, errorHandler);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, externalWalletHandler);

    final options = {
      'key': keyId,
      'amount': amountInPaise,
      'name': name,
      'description': description,
      'prefill': {'contact': contact, 'email': email},
      'currency': currency,
    };

    try {
      _razorpay.open(options);
      return completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          _razorpay.clear();
          return const PaymentResult(
            success: false,
            message: 'Payment timed out. Please try again.',
          );
        },
      );
    } catch (e) {
      _razorpay.clear();
      return PaymentResult(success: false, message: e.toString());
    }
  }
}

class HubPaymentConfig {
  HubPaymentConfig._();

  static const String merchantName = 'Donation Hub';
  static const String merchantMobile = '8140999335';
  static const String defaultMerchantUpi = '$merchantMobile@upi';

  static String normalizeUpi(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return defaultMerchantUpi;
    if (trimmed.contains('@')) return trimmed;
    if (RegExp(r'^\d{10}$').hasMatch(trimmed)) {
      return '$trimmed@upi';
    }
    return trimmed;
  }

  static bool isValidUpi(String value) {
    final vpa = normalizeUpi(value);
    return RegExp(r'^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z][a-zA-Z0-9]{1,}$')
        .hasMatch(vpa);
  }

  static String mobileFromUpi(String value) {
    final vpa = normalizeUpi(value);
    final at = vpa.indexOf('@');
    if (at <= 0) return vpa;
    return vpa.substring(0, at);
  }

  static String buildUpiUri({
    required String merchantUpi,
    required double amount,
    required String campaignTitle,
    required String transactionRef,
  }) {
    final params = <String, String>{
      'pa': normalizeUpi(merchantUpi),
      'pn': merchantName,
      'am': amount.toStringAsFixed(2),
      'cu': 'INR',
      'tn': 'Donation to $campaignTitle',
      'tr': transactionRef,
    };
    final query = params.entries
        .map(
          (entry) =>
              '${entry.key}=${Uri.encodeComponent(entry.value).replaceAll('%40', '@')}',
        )
        .join('&');
    return 'upi://pay?$query';
  }
}

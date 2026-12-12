import 'package:flutter_test/flutter_test.dart';
import 'package:online_donation_system/utils/validators.dart';

void main() {
  test('email validator works', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('user@example.com'), isNull);
  });

  test('amount validator rejects zero', () {
    expect(Validators.amount('0'), isNotNull);
    expect(Validators.amount('100'), isNull);
  });
}

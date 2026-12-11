import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_order_insights/features/auth/domain/auth_validators.dart';

void main() {
  test('rejects an empty email and accepts a valid merchant email', () {
    expect(AuthValidators.email(''), 'Enter your email');
    expect(AuthValidators.email('merchant'), 'Enter a valid email');
    expect(AuthValidators.email('merchant@curfox.lk'), isNull);
  });

  test('rejects a short password', () {
    expect(AuthValidators.password(''), 'Enter your password');
    expect(AuthValidators.password('123'), 'Password must be at least 6 characters');
    expect(AuthValidators.password('Password123'), isNull);
  });
}

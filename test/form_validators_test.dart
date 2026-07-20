import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/core/validation/form_validators.dart';

void main() {
  test('email validator rejects malformed email', () {
    expect(FormValidators.email('not-an-email'), 'Email không đúng định dạng');
    expect(FormValidators.email('student@fpt.edu.vn'), isNull);
  });

  test('Vietnam phone validator accepts local and international formats', () {
    expect(FormValidators.vietnamPhone('0912 345 678'), isNull);
    expect(FormValidators.vietnamPhone('+84 912 345 678'), isNull);
    expect(FormValidators.normalizePhone('0912-345-678'), '0912345678');
  });

  test('Vietnam phone validator rejects malformed phone', () {
    expect(
      FormValidators.vietnamPhone('12345'),
      'Số điện thoại không đúng định dạng',
    );
    expect(FormValidators.vietnamPhone('', isRequired: false), isNull);
  });
}

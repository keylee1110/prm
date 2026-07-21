abstract final class FormValidators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _vietnamPhonePattern =
      RegExp(r'^(?:0[35789]\d{8}|\+84[35789]\d{8})$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Vui lòng nhập Email';
    return _emailPattern.hasMatch(text) ? null : 'Email không đúng định dạng';
  }

  static String? vietnamPhone(
    String? value, {
    bool isRequired = true,
  }) {
    final phone = normalizePhone(value ?? '');
    if (phone.isEmpty) {
      return isRequired ? 'Vui lòng nhập số điện thoại' : null;
    }
    return _vietnamPhonePattern.hasMatch(phone)
        ? null
        : 'Số điện thoại không đúng định dạng';
  }

  static String normalizePhone(String value) =>
      value.trim().replaceAll(RegExp(r'[\s().-]'), '');
}

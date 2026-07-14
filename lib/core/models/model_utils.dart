typedef JsonMap = Map<String, dynamic>;

int intValue(dynamic value) {
  switch (value) {
    case int number:
      return number;
    case num number:
      return number.toInt();
    case String text:
      return int.tryParse(text) ?? 0;
    default:
      return 0;
  }
}

double doubleValue(dynamic value) {
  switch (value) {
    case num number:
      return number.toDouble();
    case String text:
      return double.tryParse(text) ?? 0;
    default:
      return 0;
  }
}

DateTime? dateValue(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

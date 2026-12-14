/// Utilitas konversi nilai JSON dari Laravel.
DateTime? parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

int parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

String parseString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

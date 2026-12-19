// Phone helpers, kept free of Flutter so they can be exercised directly.
//
// House rule (19 Dec): a phone number is always shown in Latin digits, in both
// languages, because he may read it out or copy it. Dates and scores keep the
// screen's own digits. The stored value is never rewritten.

/// The digits of [raw], with a leading `+` kept when it is the first character.
/// Everything else (spaces, dashes, brackets) is dropped.
String phoneDialDigits(String raw) {
  final s = raw.trim();
  final plus = s.startsWith('+');
  final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
  return plus ? '+$digits' : digits;
}

/// True when what is saved is enough of a number to show and dial. A lone `+`
/// or a couple of digits is not.
bool hasPhone(String raw) =>
    phoneDialDigits(raw).replaceAll('+', '').length >= 6;

/// The number regrouped for reading: `98765 43210`, `+91 98765 43210`,
/// `0 98765 43210`. Latin digits, always.
String prettyPhone(String raw) {
  final dial = phoneDialDigits(raw);
  final plus = dial.startsWith('+');
  final d = plus ? dial.substring(1) : dial;
  if (d.isEmpty) return '';
  if (d.length == 12 && d.startsWith('91')) {
    return '+91 ${d.substring(2, 7)} ${d.substring(7)}';
  }
  if (d.length == 11 && d.startsWith('0')) {
    return '0 ${d.substring(1, 6)} ${d.substring(6)}';
  }
  if (d.length == 10) return '${d.substring(0, 5)} ${d.substring(5)}';
  // Any other length: groups of five from the left, so it stays readable.
  final b = StringBuffer();
  for (var i = 0; i < d.length; i += 5) {
    if (i > 0) b.write(' ');
    b.write(d.substring(i, i + 5 > d.length ? d.length : i + 5));
  }
  final grouped = b.toString();
  return plus ? '+$grouped' : grouped;
}

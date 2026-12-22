/// Formatting helpers that avoid locale-data initialization surprises while
/// still producing India-appropriate output.
class Formatters {
  const Formatters._();

  /// Formats an amount using the Indian digit grouping system (₹1,23,456).
  static String inr(num amount, {bool withSymbol = true}) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    if (digits.length <= 3) {
      buffer.write(digits);
    } else {
      final lastThree = digits.substring(digits.length - 3);
      var leading = digits.substring(0, digits.length - 3);
      final groups = <String>[];
      while (leading.length > 2) {
        groups.insert(0, leading.substring(leading.length - 2));
        leading = leading.substring(0, leading.length - 2);
      }
      if (leading.isNotEmpty) groups.insert(0, leading);
      buffer
        ..write(groups.join(','))
        ..write(',')
        ..write(lastThree);
    }
    final formatted = isNegative ? '-${buffer.toString()}' : buffer.toString();
    return withSymbol ? '\u20B9$formatted' : formatted;
  }

  static String indianMobileDisplay(String value) {
    final digits = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 10) {
      return '${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    return value;
  }

  /// Locale-independent date display (dd/MM/yyyy).
  static String date(DateTime value) {
    final local = value.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }

  static String dateTime(DateTime value) {
    final local = value.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date(local)} ${two(local.hour)}:${two(local.minute)}';
  }

  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  static String maskedEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    final name = email.substring(0, at);
    final domain = email.substring(at);
    final visible = name.length <= 2 ? name[0] : name.substring(0, 2);
    return '$visible${'*' * (name.length - visible.length)}$domain';
  }
}

extension on String {
  Iterable<String> get characters => split('');
}

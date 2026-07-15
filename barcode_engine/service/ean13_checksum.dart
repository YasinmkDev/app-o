/// EAN‑13 checksum utilities.
class Ean13Checksum {
  /// Returns `true` if the provided 13‑digit string has a valid EAN‑13
  /// check digit.
  static bool isValid(String s13) {
    if (s13.length != 13) {
      return false;
    }
    if (!_isNumeric(s13)) {
      return false;
    }

    final String first12 = s13.substring(0, 12);
    final int expected = computeCheckDigit(first12);
    final int actual = int.parse(s13.substring(12, 13));
    return expected == actual;
  }

  /// Computes the EAN‑13 check digit for the first 12 digits.
  static int computeCheckDigit(String first12Digits) {
    if (first12Digits.length != 12) {
      throw ArgumentError('EAN‑13 requires exactly 12 digits for computation.');
    }
    if (!_isNumeric(first12Digits)) {
      throw ArgumentError('EAN‑13 digits must be numeric.');
    }

    int sumOdd = 0;
    int sumEven = 0;

    int index = 0;
    while (index < 12) {
      final int digit = int.parse(first12Digits[index]);
      final int position = index + 1;
      if (position % 2 == 0) {
        sumEven += digit;
      } else {
        sumOdd += digit;
      }
      index++;
    }

    final int total = sumOdd + (sumEven * 3);
    final int mod = total % 10;
    if (mod == 0) {
      return 0;
    }
    return 10 - mod;
  }

  static bool _isNumeric(String value) {
    final RegExp pattern = RegExp(r'^[0-9]+$');
    return pattern.hasMatch(value);
  }
}

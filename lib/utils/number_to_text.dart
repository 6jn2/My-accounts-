/// Utility class to convert numbers to Arabic text
class NumberToArabicText {
  /// Convert a number to Arabic text
  static String convert(double number) {
    try {
      if (number == 0) return 'صفر';

      // Split into integer and decimal parts
      int integerPart = number.toInt();
      int decimalPart = ((number - integerPart) * 100).round();

      String result = _convertInteger(integerPart);

      if (decimalPart > 0) {
        result +=
            ' و${_convertInteger(decimalPart)} ${decimalPart == 1 ? 'فلس' : 'فلساً'}';
      }

      return result;
    } catch (_) {
      return '';
    }
  }

  static String _convertInteger(int number) {
    if (number == 0) return '';
    if (number < 10) return _ones(number);
    if (number < 100) return _tens(number);
    if (number < 1000) return _hundreds(number);
    if (number < 1000000) return _thousands(number);
    if (number < 1000000000) return _millions(number);
    return _billions(number);
  }

  static String _ones(int number) {
    const ones = [
      '',
      'واحد',
      'اثنان',
      'ثلاثة',
      'أربعة',
      'خمسة',
      'ستة',
      'سبعة',
      'ثمانية',
      'تسعة',
    ];
    if (number < 0 || number >= ones.length) return '';
    return ones[number];
  }

  static String _tens(int number) {
    if (number < 10) return _ones(number);
    if (number == 10) return 'عشرة';
    if (number == 11) return 'أحد عشر';
    if (number == 12) return 'اثنا عشر';
    if (number < 20) return _ones(number - 10) + ' عشر';

    const tens = [
      '',
      '',
      'عشرون',
      'ثلاثون',
      'أربعون',
      'خمسون',
      'ستون',
      'سبعون',
      'ثمانون',
      'تسعون',
    ];

    int tensDigit = number ~/ 10;
    int onesDigit = number % 10;

    if (onesDigit == 0) return tens[tensDigit];
    return _ones(onesDigit) + ' و' + tens[tensDigit];
  }

  static String _hundreds(int number) {
    int hundredsDigit = number ~/ 100;
    int remainder = number % 100;

    String hundredsText;
    if (hundredsDigit == 1) {
      hundredsText = 'مئة';
    } else if (hundredsDigit == 2) {
      hundredsText = 'مئتان';
    } else if (hundredsDigit >= 3 && hundredsDigit <= 9) {
      hundredsText = _ones(hundredsDigit) + ' مئة';
    } else {
      hundredsText = '';
    }

    if (remainder == 0) return hundredsText;
    return hundredsText + ' و' + _tens(remainder);
  }

  static String _thousands(int number) {
    int thousandsDigit = number ~/ 1000;
    int remainder = number % 1000;

    String thousandsText;
    if (thousandsDigit == 1) {
      thousandsText = 'ألف';
    } else if (thousandsDigit == 2) {
      thousandsText = 'ألفان';
    } else if (thousandsDigit >= 3 && thousandsDigit <= 9) {
      thousandsText = _ones(thousandsDigit) + ' آلاف';
    } else if (thousandsDigit == 10) {
      thousandsText = 'عشرة آلاف';
    } else {
      thousandsText = _convertInteger(thousandsDigit) + ' ألف';
    }

    if (remainder == 0) return thousandsText;
    return thousandsText + ' و' + _convertInteger(remainder);
  }

  static String _millions(int number) {
    int millionsDigit = number ~/ 1000000;
    int remainder = number % 1000000;

    String millionsText;
    if (millionsDigit == 1) {
      millionsText = 'مليون';
    } else if (millionsDigit == 2) {
      millionsText = 'مليونان';
    } else if (millionsDigit >= 3 && millionsDigit <= 9) {
      millionsText = _ones(millionsDigit) + ' ملايين';
    } else if (millionsDigit == 10) {
      millionsText = 'عشرة ملايين';
    } else {
      millionsText = _convertInteger(millionsDigit) + ' مليون';
    }

    if (remainder == 0) return millionsText;
    return millionsText + ' و' + _convertInteger(remainder);
  }

  static String _billions(int number) {
    int billionsDigit = number ~/ 1000000000;
    int remainder = number % 1000000000;

    String billionsText;
    if (billionsDigit == 1) {
      billionsText = 'مليار';
    } else if (billionsDigit == 2) {
      billionsText = 'ملياران';
    } else if (billionsDigit >= 3 && billionsDigit <= 9) {
      billionsText = _ones(billionsDigit) + ' مليارات';
    } else {
      billionsText = _convertInteger(billionsDigit) + ' مليار';
    }

    if (remainder == 0) return billionsText;
    return billionsText + ' و' + _convertInteger(remainder);
  }
}

/// Indonesian currency, date, and time formatting helpers.
class AppFormat {
  AppFormat._();

  static final _thousandSepRegex = RegExp(r'(?<=\d)(?=(\d{3})+$)');

  static const _indonesianMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Formats a numeric amount into Indonesian Rupiah, e.g. `Rp50.000`.
  static String rupiah(num value) {
    final isNegative = value < 0;
    final formatted = value
        .abs()
        .toStringAsFixed(0)
        .replaceAllMapped(_thousandSepRegex, (_) => '.');
    return '${isNegative ? '-' : ''}Rp$formatted';
  }

  /// Formats a signed Rupiah amount, e.g. `+Rp15.000` or `-Rp5.000`.
  static String signedRupiah(int amount, bool isIncome) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${rupiah(amount.abs())}';
  }

  /// Formats Rupiah into compact Indonesian shorthand, e.g. `Rp50rb`, `Rp1,2jt`.
  static String compactRupiah(int value) {
    final isNegative = value < 0;
    final abs = value.abs();
    final sign = isNegative ? '-' : '';

    if (abs >= 1000000000) {
      return '${sign}Rp${_trimDecimal(abs / 1000000000)}M';
    }
    if (abs >= 1000000) {
      return '${sign}Rp${_trimDecimal(abs / 1000000)}jt';
    }
    if (abs >= 1000) {
      return '${sign}Rp${_trimDecimal(abs / 1000)}rb';
    }
    return rupiah(value);
  }

  static String _trimDecimal(double number) {
    final oneDecimal = number.toStringAsFixed(1);
    if (oneDecimal.endsWith('.0')) {
      return oneDecimal.substring(0, oneDecimal.length - 2);
    }
    return oneDecimal.replaceAll('.', ',');
  }

  /// Formats a date into Indonesian relative or short label:
  /// `Hari Ini`, `Kemarin`, or `dd MMM yyyy`.
  static String dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) return 'Hari Ini';
    if (diffDays == 1) return 'Kemarin';

    final day = date.day.toString().padLeft(2, '0');
    final month = _indonesianMonths[date.month - 1];
    return '$day $month ${date.year}';
  }

  /// Formats time into 24-hour `HH:mm`.
  static String timeLabel(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

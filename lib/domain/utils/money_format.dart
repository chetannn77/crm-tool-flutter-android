import 'package:intl/intl.dart';
import '../models/deal_stage.dart';

class MoneyFormat {
  MoneyFormat._();

  static const int maxPaise = 999999999999;

  static final NumberFormat _inrWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _ledgerDecimal = NumberFormat.decimalPatternDigits(
    locale: 'en_IN',
    decimalDigits: 2,
  );

  static String formatInr(int paise) {
    final absPaise = paise.abs();
    final sign = paise < 0 ? '-' : '';
    final formatted = absPaise % 100 == 0
        ? _inrWhole.format(absPaise ~/ 100)
        : _inrDecimal.format(absPaise / 100.0);
    return '$sign$formatted';
  }

  static String formatLedger(int paise) {
    return _ledgerDecimal.format(paise / 100.0);
  }

  static String paiseToEditable(int paise) {
    if (paise <= 0) return '';
    if (paise % 100 == 0) return (paise ~/ 100).toString();
    return (paise / 100.0).toStringAsFixed(2);
  }

  static int parseAmountToPaise(String raw, {bool allowZero = true}) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      if (allowZero) return 0;
      throw const FormatException('Enter an amount greater than zero.');
    }
    final valid = RegExp(r'^(?:\d{1,10}(?:\.\d{0,2})?|\.\d{1,2})$');
    if (!valid.hasMatch(cleaned)) {
      throw const FormatException(
        'Enter a valid non-negative amount with up to two decimals.',
      );
    }
    final parts = cleaned.split('.');
    final rupees = parts[0].isEmpty ? 0 : int.parse(parts[0]);
    final frac = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
    final paise = rupees * 100 + int.parse(frac);
    if (paise > maxPaise) {
      throw const FormatException('Amount exceeds the supported limit.');
    }
    if (!allowZero && paise <= 0) {
      throw const FormatException('Enter an amount greater than zero.');
    }
    return paise;
  }

  static void validateSettlement({
    required DealStage targetStage,
    required int effectiveAmountPaise,
    required int receivedAmountPaise,
  }) {
    if (targetStage == DealStage.completed &&
        effectiveAmountPaise > receivedAmountPaise) {
      throw FormatException(
        'Record the remaining ${formatInr(effectiveAmountPaise - receivedAmountPaise)} balance before marking Completed.',
      );
    }
  }
}

import 'package:intl/intl.dart';

class DateHelper {
  // O'zbek tilida oy nomlari
  static const Map<int, String> uzbekMonths = {
    1: 'Yanvar',
    2: 'Fevral',
    3: 'Mart',
    4: 'Aprel',
    5: 'May',
    6: 'Iyun',
    7: 'Iyul',
    8: 'Avgust',
    9: 'Sentabr',
    10: 'Oktabr',
    11: 'Noyabr',
    12: 'Dekabr',
  };

  // O'zbek tilida hafta kunlari
  static const Map<int, String> uzbekWeekdays = {
    1: 'Dushanba',
    2: 'Seshanba',
    3: 'Chorshanba',
    4: 'Payshanba',
    5: 'Juma',
    6: 'Shanba',
    7: 'Yakshanba',
  };

  // Formatni o'zbek tiliga o'girish
  static String formatUzbek(DateTime date, {bool includeWeekday = true}) {
    final day = date.day;
    final month = uzbekMonths[date.month] ?? '';
    final year = date.year;
    final weekday = uzbekWeekdays[date.weekday] ?? '';

    if (includeWeekday) {
      return '$day $month $year, $weekday';
    } else {
      return '$day $month $year';
    }
  }

  // Qisqa format (faqat sana)
  static String formatShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  // Vaqt formati
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  // To'liq format (sana + vaqt)
  static String formatFull(DateTime date) {
    return '${formatUzbek(date, includeWeekday: false)}, ${formatTime(date)}';
  }

  // Nisbiy vaqt (bugun, kecha, va h.k.)
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateDay = DateTime(date.year, date.month, date.day);

    if (dateDay == today) {
      return 'Bugun, ${formatTime(date)}';
    } else if (dateDay == yesterday) {
      return 'Kecha, ${formatTime(date)}';
    } else if (now.difference(date).inDays < 7) {
      final weekday = uzbekWeekdays[date.weekday] ?? '';
      return '$weekday, ${formatTime(date)}';
    } else {
      return formatUzbek(date, includeWeekday: false);
    }
  }
}

// Currency formatter
class CurrencyHelper {
  static String format(double amount, {bool compact = false}) {
    if (compact && amount >= 1000) {
      if (amount >= 1000000) {
        return '${(amount / 1000000).toStringAsFixed(1)}M so\'m';
      } else {
        return '${(amount / 1000).toStringAsFixed(0)}K so\'m';
      }
    }
    
    final formatter = NumberFormat('#,##0', 'en_US');
    return '${formatter.format(amount)} so\'m';
  }

  static String formatWithoutSymbol(double amount) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return formatter.format(amount);
  }
}
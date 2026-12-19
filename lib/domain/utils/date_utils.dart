import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _longDate = DateFormat('EEEE, d MMM yyyy');
  static final DateFormat _timestamp = DateFormat('d MMM, hh:mm a');

  static String dateKey(DateTime dt) {
    final local = dt.toLocal();
    return _isoDate.format(DateTime(local.year, local.month, local.day));
  }

  static String timeKey(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String addDaysKey(String dayKey, int offset) {
    final parsed = DateTime.parse('${dayKey}T12:00:00');
    final next = parsed.add(Duration(days: offset));
    return _isoDate.format(next);
  }

  static String nextMondayKey(String dayKey) {
    final parsed = DateTime.parse('${dayKey}T12:00:00');
    final delta = (8 - parsed.weekday) % 7;
    return addDaysKey(dayKey, delta == 0 ? 7 : delta);
  }

  static String formatDate(String? dayKey, {bool long = false}) {
    if (dayKey == null || dayKey.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse('${dayKey}T12:00:00');
    if (parsed == null) return dayKey;
    return (long ? _longDate : _shortDate).format(parsed);
  }

  static String formatTimestamp(DateTime dt) => _timestamp.format(dt.toLocal());

  static bool isValidTime(String? value) {
    if (value == null) return false;
    return RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value.trim());
  }

  static int? parseTimeMinutes(String? value) {
    if (!isValidTime(value)) return null;
    final parts = value!.trim().split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String formatTime12(String? hhmm) {
    if (!isValidTime(hhmm)) return '';
    final parts = hhmm!.trim().split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final suffix = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $suffix';
  }
}

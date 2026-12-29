import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM');
  static final DateFormat _weekdayFormat = DateFormat('EEEE');
  static final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);
  static String formatDayMonth(DateTime date) => _dayMonthFormat.format(date);
  static String formatWeekday(DateTime date) => _weekdayFormat.format(date);
  static String toIsoDate(DateTime date) => _isoDateFormat.format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age < 0 ? 0 : age;
  }

  /// Generates time slots between [startTime] and [endTime] (HH:mm 24h)
  /// skipping optional [breakStart]..[breakEnd] using [slotDurationMinutes].
  static List<String> generateSlots({
    required String startTime,
    required String endTime,
    String? breakStart,
    String? breakEnd,
    int slotDurationMinutes = 30,
  }) {
    final startMin = _toMinutes(startTime);
    final endMin = _toMinutes(endTime);
    final bStart = breakStart != null && breakStart.isNotEmpty ? _toMinutes(breakStart) : -1;
    final bEnd = breakEnd != null && breakEnd.isNotEmpty ? _toMinutes(breakEnd) : -1;

    final slots = <String>[];
    var current = startMin;
    while (current + slotDurationMinutes <= endMin) {
      final slotEnd = current + slotDurationMinutes;
      final overlapsBreak = bStart >= 0 && bEnd > bStart && (current < bEnd && slotEnd > bStart);
      if (!overlapsBreak) {
        slots.add(_fromMinutes(current));
      }
      current = slotEnd;
    }
    return slots;
  }

  static String addMinutes(String time24, int minutes) {
    return _fromMinutes(_toMinutes(time24) + minutes);
  }

  static String format12Hour(String time24) {
    final mins = _toMinutes(time24);
    final h = mins ~/ 60;
    final m = mins % 60;
    final period = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '${hour12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  static int _toMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  static String _fromMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).clamp(0, 23);
    final m = totalMinutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}

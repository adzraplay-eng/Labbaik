import 'package:hijri/hijri_calendar.dart';

import 'tasbih_strings.dart';

/// '27 Jumada I 1448' (Umm al-Qura calendar).
String hijriLabel(DateTime d) {
  final h = HijriCalendar.fromDate(d);
  return '${h.hDay} ${TasbihStrings.hijriMonths[h.hMonth - 1]} ${h.hYear}';
}

/// 'Saturday, November 7'.
String dayLabel(DateTime d) =>
    '${TasbihStrings.weekdays[d.weekday - 1]}, '
    '${TasbihStrings.months[d.month - 1]} ${d.day}';

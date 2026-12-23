import 'package:hijri/hijri_calendar.dart';

/// Small formatting helpers of the prayer screens.
String cityTitle(String name) => name
    .split(' ')
    .map(
      (w) => w.isEmpty || w.startsWith('D.I')
          ? w
          : w == 'DKI'
          ? w
          : '${w[0]}${w.substring(1).toLowerCase()}',
    )
    .join(' ');

String countdownText(Duration left) {
  // Round up, so "0 menit" never shows before the time has come.
  final seconds = (left.inMilliseconds / 1000).ceil();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(seconds ~/ 3600)}:${two(seconds ~/ 60 % 60)}:'
      '${two(seconds % 60)}';
}

const _hijriMonths = [
  'Muharram',
  'Safar',
  'Rabiul Awal',
  'Rabiul Akhir',
  'Jumadil Awal',
  'Jumadil Akhir',
  'Rajab',
  'Syakban',
  'Ramadan',
  'Syawal',
  'Zulkaidah',
  'Zulhijah',
];

/// Umm al-Qura calendar. Indonesia's official date can differ by a day.
String hijriText(DateTime date) {
  final hijri = HijriCalendar.fromDate(
    DateTime(date.year, date.month, date.day),
  );
  return '${hijri.hDay} ${_hijriMonths[hijri.hMonth - 1]} ${hijri.hYear} H';
}

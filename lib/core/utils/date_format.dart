/// Indonesian date formatting, e.g. "Senin, 14 Desember 2026".
///
/// Only the Gregorian (Masehi) date is shown for now. The Hijri date will be
/// added in Phase 5 using a reliable calculation library, because CLAUDE.md
/// forbids showing Islamic dates without a reliable source.
abstract final class AppDateFormat {
  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// DateTime.weekday is 1 (Monday) to 7 (Sunday).
  static String fullDate(DateTime date) =>
      '${_days[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]} ${date.year}';
}

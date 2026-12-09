import 'package:hijri/hijri_calendar.dart';

const List<String> hijriMonthNames = [
  'Muharram',
  'Safar',
  'Rabiul Awal',
  'Rabiul Akhir',
  'Jumadil Awal',
  'Jumadil Akhir',
  'Rajab',
  'Syaban',
  'Ramadan',
  'Syawal',
  'Dzulqadah',
  'Dzulhijjah',
];

const List<String> weekdayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> monthNames = [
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

/// Tanggal hijriah ringkas, dihitung dengan kalender Umm al-Qura
/// (paket `hijri`) ditambah koreksi manual dari pengaturan.
class HijriInfo {
  final int year;
  final int month;
  final int day;

  const HijriInfo({required this.year, required this.month, required this.day});

  factory HijriInfo.fromDate(DateTime date, {int offsetDays = 0}) {
    final target = DateTime(date.year, date.month, date.day)
        .add(Duration(days: offsetDays));
    try {
      final h = HijriCalendar.fromDate(target);
      final month = h.hMonth.clamp(1, 12);
      final day = h.hDay.clamp(1, 30);
      return HijriInfo(year: h.hYear, month: month, day: day);
    } catch (_) {
      return HijriInfo._tabular(target);
    }
  }

  /// Cadangan aritmetika sederhana bila data Umm al-Qura di luar jangkauan.
  factory HijriInfo._tabular(DateTime date) {
    final jd = _gregorianToJdn(date.year, date.month, date.day);
    final l0 = jd - 1948440 + 10632;
    final n = (l0 - 1) ~/ 10631;
    var l = l0 - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final m = (24 * l) ~/ 709;
    final d = l - (709 * m) ~/ 24;
    final y = 30 * n + j - 30;
    return HijriInfo(year: y, month: m.clamp(1, 12), day: d.clamp(1, 30));
  }

  String get monthName => hijriMonthNames[(month - 1).clamp(0, 11)];

  bool get isRamadan => month == 9;

  /// Hari keberapa di bulan hijriah ini.
  bool get isAyyamulBidh => day == 13 || day == 14 || day == 15;

  String get shortLabel => '$day $monthName $year H';

  String get fullLabel => '$day $monthName $year H';
}

int _gregorianToJdn(int y, int m, int d) {
  final a = ((14 - m) / 12).floor();
  final y2 = y + 4800 - a;
  final m2 = m + 12 * a - 3;
  return d +
      ((153 * m2 + 2) / 5).floor() +
      365 * y2 +
      (y2 / 4).floor() -
      (y2 / 100).floor() +
      (y2 / 400).floor() -
      32045;
}

String formatDateId(DateTime date) =>
    '${date.day} ${monthNames[date.month - 1]} ${date.year}';

String formatDateShortId(DateTime date) =>
    '${date.day} ${monthNames[date.month - 1].substring(0, 3)}';

String weekdayName(DateTime date) => weekdayNames[date.weekday - 1];

String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatClock(DateTime time) =>
    '${twoDigits(time.hour)}:${twoDigits(time.minute)}';

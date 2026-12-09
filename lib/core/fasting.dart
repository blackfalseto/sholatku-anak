import 'hijri_date.dart';

enum FastingKind { ramadan, ayyamulBidh, monday, thursday, sunnah, none }

/// Catatan puasa harian: tidak puasa, setengah hari, atau penuh.
enum FastingMode { none, half, full }

class FastingInfo {
  final FastingKind kind;
  final String title;
  final String subtitle;
  final String emoji;

  const FastingInfo({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });

  bool get recommended => kind != FastingKind.none;
}

/// Jenis puasa yang disunnahkan pada tanggal tertentu.
FastingInfo fastingInfoFor(DateTime date, HijriInfo hijri) {
  if (hijri.isRamadan) {
    return FastingInfo(
      kind: FastingKind.ramadan,
      title: 'Puasa Ramadan',
      subtitle: 'Hari ke-${hijri.day} Ramadan ${hijri.year} H',
      emoji: '🌙',
    );
  }
  if (hijri.isAyyamulBidh) {
    return FastingInfo(
      kind: FastingKind.ayyamulBidh,
      title: 'Puasa Ayyamul Bidh',
      subtitle: 'Hari putih: ${hijri.day} ${hijri.monthName}',
      emoji: '🌕',
    );
  }
  if (date.weekday == DateTime.monday) {
    return const FastingInfo(
      kind: FastingKind.monday,
      title: 'Puasa Senin',
      subtitle: 'Puasa sunnah hari Senin',
      emoji: '🌤️',
    );
  }
  if (date.weekday == DateTime.thursday) {
    return const FastingInfo(
      kind: FastingKind.thursday,
      title: 'Puasa Kamis',
      subtitle: 'Puasa sunnah hari Kamis',
      emoji: '🌥️',
    );
  }
  return const FastingInfo(
    kind: FastingKind.none,
    title: 'Hari ini tidak ada puasa khusus',
    subtitle: 'Kamu tetap bisa puasa sunnah kalau kuat',
    emoji: '🍃',
  );
}

/// Rangkaian hari puasa yang disunnahkan dalam [days] hari ke depan.
List<DateTime> upcomingFastingDays(DateTime start, int days) {
  final list = <DateTime>[];
  for (var i = 1; i <= days; i++) {
    final date = start.add(Duration(days: i));
    if (date.weekday == DateTime.monday || date.weekday == DateTime.thursday) {
      list.add(date);
      continue;
    }
    // Ayyamul Bidh bergantung tanggal hijriah, dicek di UI dengan offset.
  }
  return list;
}

/// Saran puasa 14 hari ke depan lengkap dengan label hijriahnya.
class FastingSuggestion {
  final DateTime date;
  final HijriInfo hijri;
  final FastingInfo info;

  const FastingSuggestion({
    required this.date,
    required this.hijri,
    required this.info,
  });
}

List<FastingSuggestion> fastingSuggestions(
  DateTime start, {
  int days = 14,
  int hijriOffset = 0,
}) {
  final result = <FastingSuggestion>[];
  for (var i = 1; i <= days; i++) {
    final date = start.add(Duration(days: i));
    final hijri = HijriInfo.fromDate(date, offsetDays: hijriOffset);
    final info = fastingInfoFor(date, hijri);
    if (info.kind == FastingKind.monday ||
        info.kind == FastingKind.thursday ||
        info.kind == FastingKind.ayyamulBidh) {
      result.add(FastingSuggestion(date: date, hijri: hijri, info: info));
    }
  }
  return result;
}

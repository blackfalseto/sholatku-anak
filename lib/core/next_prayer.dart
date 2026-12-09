import 'prayer_times.dart';

/// Waktu sholat berikutnya beserta rentang ke waktu sebelumnya.
class NextPrayerInfo {
  final String key;
  final DateTime time;
  final DateTime previous;

  const NextPrayerInfo({
    required this.key,
    required this.time,
    required this.previous,
  });

  Duration timeLeft(DateTime now) => time.difference(now);

  double progress(DateTime now) {
    final total = time.difference(previous).inSeconds;
    if (total <= 0) return 0;
    final done = now.difference(previous).inSeconds;
    return (done / total).clamp(0.0, 1.0);
  }

  String get label => PrayerTimes.labels[key] ?? key;
}

/// Sholat wajib yang ditampilkan pada kartu "berikutnya".
const List<String> kNextPrayerKeys = [
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha',
];

NextPrayerInfo? nextPrayer({
  required Map<String, DateTime> today,
  required Map<String, DateTime> tomorrow,
  required DateTime now,
}) {
  DateTime? previous;
  for (final key in kNextPrayerKeys) {
    final time = today[key];
    if (time == null) continue;
    if (time.isAfter(now)) {
      return NextPrayerInfo(
        key: key,
        time: time,
        previous: previous ?? _guessPrevious(key, today, now),
      );
    }
    previous = time;
  }
  final fajr = tomorrow['fajr'];
  if (fajr == null) return null;
  return NextPrayerInfo(
    key: 'fajr',
    time: fajr,
    previous: previous ?? now,
  );
}

DateTime _guessPrevious(
    String key, Map<String, DateTime> today, DateTime now) {
  if (key == 'fajr') {
    final isha = today['isha'];
    if (isha != null) {
      return isha.subtract(const Duration(days: 1));
    }
  }
  return now;
}

String countdownLabel(Duration duration) {
  if (duration.isNegative) return 'sekarang';
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  if (hours > 0) return '$hours jam $minutes menit';
  if (minutes > 0) return '$minutes menit $seconds detik';
  return '$seconds detik';
}

String clockCountdown(Duration duration) {
  if (duration.isNegative) return '00:00:00';
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  return '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sholatku/core/prayer_times.dart';

DateTime at(String clock) {
  final parts = clock.split(':').map(int.parse).toList();
  return DateTime(2026, 12, 9, parts[0], parts[1]);
}

void expectWithin(String actual, String expected, {int tolerance = 2}) {
  final a = actual.split(':').map(int.parse).toList();
  final b = expected.split(':').map(int.parse).toList();
  final diff = (a[0] * 60 + a[1]) - (b[0] * 60 + b[1]);
  expect(diff.abs() <= tolerance, isTrue,
      reason: 'Diharapkan $expected, hasil $actual (selisih $diff menit)');
}

String clock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

void main() {
  group('Perhitungan waktu sholat', () {
    test('Jakarta 9 Desember 2026 sesuai acuan Kemenag', () {
      const times = PrayerTimes(
        latitude: -6.2088,
        longitude: 106.8456,
        timezoneHours: 7,
      );
      final result = times.forDate(DateTime(2026, 12, 9));

      expectWithin(clock(result['fajr']!), '04:06');
      expectWithin(clock(result['sunrise']!), '05:31');
      expectWithin(clock(result['dhuhr']!), '11:45');
      expectWithin(clock(result['asr']!), '15:12');
      expectWithin(clock(result['maghrib']!), '17:59');
      expectWithin(clock(result['isha']!), '19:15');
    });

    test('Urutan waktu konsisten sepanjang tahun', () {
      const times = PrayerTimes(
        latitude: -6.9175,
        longitude: 107.6191,
        timezoneHours: 7,
      );
      for (var month = 1; month <= 12; month++) {
        for (final day in [1, 14, 28]) {
          final date = DateTime(2027, month, day);
          if (date.month != month) continue;
          final r = times.forDate(date);
          final order = [
            'imsak',
            'fajr',
            'sunrise',
            'dhuhr',
            'asr',
            'maghrib',
            'isha',
          ];
          for (var i = 1; i < order.length; i++) {
            expect(
              r[order[i]]!.isAfter(r[order[i - 1]]!),
              isTrue,
              reason:
                  '${order[i]} harus setelah ${order[i - 1]} pada $date',
            );
          }
        }
      }
    });

    test('Lintang tinggi di musim panas tidak crash', () {
      const times = PrayerTimes(
        latitude: 51.5074,
        longitude: -0.1278,
        timezoneHours: 1,
        settings: PrayerSettings(fajrAngle: 18, ishaAngle: 17),
      );
      final r = times.forDate(DateTime(2027, 6, 21));
      expect(r.containsKey('fajr'), isTrue);
      expect(r.containsKey('isha'), isTrue);
      expect(r['fajr']!.isBefore(r['sunrise']!), isTrue);
      expect(r['isha']!.isAfter(r['maghrib']!), isTrue);
    });

    test('Metode Umm al-Qura memakai selang 90 menit untuk Isya', () {
      const times = PrayerTimes(
        latitude: 21.4225,
        longitude: 39.8262,
        timezoneHours: 3,
        settings: PrayerSettings(
          fajrAngle: 18.5,
          ishaAngle: 0,
          ishaMinutes: 90,
        ),
      );
      final r = times.forDate(DateTime(2027, 3, 12));
      final diff = r['isha']!.difference(r['maghrib']!).inMinutes;
      expect(diff, closeTo(90, 1));
    });

    test('Tanggal tidak mengubah zona waktu hasil', () {
      const times = PrayerTimes(
        latitude: -6.2088,
        longitude: 106.8456,
        timezoneHours: 7,
      );
      final a = times.forDate(DateTime(2026, 12, 9));
      final b = times.forDate(DateTime(2026, 12, 9));
      expect(clock(a['fajr']!), clock(b['fajr']!));
    });
  });
}

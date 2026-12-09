import 'package:flutter_test/flutter_test.dart';
import 'package:sholatku/core/fasting.dart';
import 'package:sholatku/core/hijri_date.dart';
import 'package:sholatku/core/next_prayer.dart';

void main() {
  group('Kalender hijriah', () {
    test('9 Desember 2026 = 29 Jumadil Akhir 1448', () {
      final hijri = HijriInfo.fromDate(DateTime(2026, 12, 9));
      expect(hijri.year, 1448);
      expect(hijri.month, 6);
      expect(hijri.day, 29);
      expect(hijri.monthName, 'Jumadil Akhir');
    });

    test('18 Februari 2027 masuk Ramadan', () {
      final hijri = HijriInfo.fromDate(DateTime(2027, 2, 18));
      expect(hijri.isRamadan, isTrue);
      expect(hijri.month, 9);
      expect(hijri.year, 1448);
    });

    test('Offset hari menggeser tanggal hijriah', () {
      final base = HijriInfo.fromDate(DateTime(2027, 2, 18));
      final shifted =
          HijriInfo.fromDate(DateTime(2027, 2, 18), offsetDays: 1);
      expect(shifted.day, base.day + 1);
    });
  });

  group('Jenis puasa', () {
    test('Ramadan dikenali dari bulan hijriah', () {
      final date = DateTime(2027, 2, 18);
      final info = fastingInfoFor(date, HijriInfo.fromDate(date));
      expect(info.kind, FastingKind.ramadan);
      expect(info.recommended, isTrue);
    });

    test('Senin dan Kamis tercatat sebagai puasa sunnah', () {
      final monday = DateTime(2026, 12, 14);
      expect(monday.weekday, DateTime.monday);
      final info = fastingInfoFor(monday, HijriInfo.fromDate(monday));
      expect(info.kind, FastingKind.monday);

      final thursday = DateTime(2026, 12, 17);
      expect(thursday.weekday, DateTime.thursday);
      expect(fastingInfoFor(thursday, HijriInfo.fromDate(thursday)).kind,
          FastingKind.thursday);
    });

    test('Saran puasa 21 hari hanya berisi hari sunnah', () {
      final list = fastingSuggestions(DateTime(2026, 12, 9), days: 21);
      expect(list, isNotEmpty);
      for (final item in list) {
        expect(item.info.recommended, isTrue);
      }
    });
  });

  group('Sholat berikutnya', () {
    test('Memilih waktu terdekat setelah sekarang', () {
      final today = {
        'fajr': DateTime(2026, 12, 9, 4, 6),
        'dhuhr': DateTime(2026, 12, 9, 11, 45),
        'asr': DateTime(2026, 12, 9, 15, 12),
        'maghrib': DateTime(2026, 12, 9, 17, 59),
        'isha': DateTime(2026, 12, 9, 19, 15),
      };
      final tomorrow = {
        'fajr': DateTime(2026, 12, 10, 4, 6),
      };
      final next = nextPrayer(
        today: today,
        tomorrow: tomorrow,
        now: DateTime(2026, 12, 9, 12, 0),
      );
      expect(next, isNotNull);
      expect(next!.key, 'asr');
      expect(next.time, DateTime(2026, 12, 9, 15, 12));
    });

    test('Setelah Isya memakai Subuh besok', () {
      final today = {
        'fajr': DateTime(2026, 12, 9, 4, 6),
        'dhuhr': DateTime(2026, 12, 9, 11, 45),
        'asr': DateTime(2026, 12, 9, 15, 12),
        'maghrib': DateTime(2026, 12, 9, 17, 59),
        'isha': DateTime(2026, 12, 9, 19, 15),
      };
      final tomorrow = {
        'fajr': DateTime(2026, 12, 10, 4, 6),
      };
      final next = nextPrayer(
        today: today,
        tomorrow: tomorrow,
        now: DateTime(2026, 12, 9, 22, 0),
      );
      expect(next!.key, 'fajr');
      expect(next.time.day, 10);
    });

    test('Label hitung waktu tidak negatif', () {
      expect(clockCountdown(const Duration(seconds: -5)), '00:00:00');
      expect(clockCountdown(const Duration(hours: 1, minutes: 2, seconds: 3)),
          '01:02:03');
    });
  });
}

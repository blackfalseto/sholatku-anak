import 'dart:math' as math;

/// Lima sholat wajib, urut dari Subuh sampai Isya.
const List<String> kObligatoryPrayers = [
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha',
];

/// Kumpulan sudut perhitungan (derajat) untuk waktu sholat.
class PrayerSettings {
  final double fajrAngle;
  final double ishaAngle;

  /// Jika diisi, Isya dihitung dari Maghrib + menit ini (mis. Umm al-Qura).
  final int? ishaMinutes;

  const PrayerSettings({
    required this.fajrAngle,
    required this.ishaAngle,
    this.ishaMinutes,
  });
}

enum CalcMethod { kemenag, mwl, ummAlQura, egypt }

extension CalcMethodInfo on CalcMethod {
  String get label {
    switch (this) {
      case CalcMethod.kemenag:
        return 'Kemenag RI';
      case CalcMethod.mwl:
        return 'Muslim World League';
      case CalcMethod.ummAlQura:
        return 'Umm al-Qura';
      case CalcMethod.egypt:
        return 'Egyptian Authority';
    }
  }

  String get hint {
    switch (this) {
      case CalcMethod.kemenag:
        return 'Subuh 20°, Isya 18° - dipakai di Indonesia';
      case CalcMethod.mwl:
        return 'Subuh 18°, Isya 17° - standar internasional';
      case CalcMethod.ummAlQura:
        return 'Subuh 18.5°, Isya 90 menit setelah Maghrib';
      case CalcMethod.egypt:
        return 'Subuh 19.5°, Isya 17.5°';
    }
  }

  PrayerSettings get settings {
    switch (this) {
      case CalcMethod.kemenag:
        return const PrayerSettings(fajrAngle: 20, ishaAngle: 18);
      case CalcMethod.mwl:
        return const PrayerSettings(fajrAngle: 18, ishaAngle: 17);
      case CalcMethod.ummAlQura:
        return const PrayerSettings(
            fajrAngle: 18.5, ishaAngle: 0, ishaMinutes: 90);
      case CalcMethod.egypt:
        return const PrayerSettings(fajrAngle: 19.5, ishaAngle: 17.5);
    }
  }
}

/// Perhitungan waktu sholat memakai algoritma astronomi PrayTimes.
/// Murni Dart (tanpa Flutter) supaya mudah diuji.
class PrayerTimes {
  final double latitude;
  final double longitude;

  /// Offset zona waktu lokasi dalam jam, mis. WIB = 7.
  final double timezoneHours;
  final PrayerSettings settings;

  const PrayerTimes({
    required this.latitude,
    required this.longitude,
    required this.timezoneHours,
    this.settings = const PrayerSettings(fajrAngle: 20, ishaAngle: 18),
  });

  static const List<String> order = [
    'imsak',
    'fajr',
    'sunrise',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  static const Map<String, String> labels = {
    'imsak': 'Imsak',
    'fajr': 'Subuh',
    'sunrise': 'Terbit',
    'dhuhr': 'Dzuhur',
    'asr': 'Ashar',
    'maghrib': 'Maghrib',
    'isha': 'Isya',
  };

  /// Waktu sholat untuk tanggal [date] (jam dinding lokasi).
  Map<String, DateTime> forDate(DateTime date) {
    final y = date.year;
    final m = date.month;
    final d = date.day;
    final jd = _julian(y, m, d) - longitude / (15 * 24);

    final sunrise = _sunAngleTime(jd, 0.833, ccw: true);
    final sunset = _sunAngleTime(jd, 0.833, ccw: false);
    final dhuhr = _midDay(jd) + 0.0;

    var fajr = _sunAngleTime(jd, settings.fajrAngle, ccw: true);
    double? isha;
    if (settings.ishaMinutes != null) {
      isha = sunset == null ? null : sunset + settings.ishaMinutes! / 60.0;
    } else {
      isha = _sunAngleTime(jd, settings.ishaAngle, ccw: false);
    }

    // Aturan lintang tinggi: bila sudut tidak tercapai, pakai tengah malam.
    if (fajr == null && sunrise != null && sunset != null) {
      final night = _nightDuration(sunset, sunrise);
      fajr = sunrise - night / 2;
    }
    if (isha == null && sunrise != null && sunset != null) {
      final night = _nightDuration(sunset, sunrise);
      isha = sunset + night / 2;
    }

    final raw = <String, double?>{
      'imsak': fajr == null ? null : fajr - 10 / 60.0,
      'fajr': fajr,
      'sunrise': sunrise,
      'dhuhr': dhuhr,
      'asr': _asrTime(jd, 1),
      'maghrib': sunset,
      'isha': isha,
    };

    final result = <String, DateTime>{};
    for (final key in order) {
      final value = raw[key];
      if (value == null) continue;
      result[key] = _toDateTime(date, value);
    }
    return result;
  }

  DateTime _toDateTime(DateTime date, double hours) {
    // Jangan dibulatkan ke 0-24 jam: waktu lintang tinggi bisa melewati
    // tengah malam, dan pergeseran harinya harus ikut terbawa.
    final total = ((hours + timezoneHours - longitude / 15.0) * 60).round();
    final dayShift = (total / (24 * 60)).floor();
    final minutes = total % (24 * 60);
    final base = DateTime(date.year, date.month, date.day);
    return base.add(Duration(days: dayShift, minutes: minutes));
  }

  static double _nightDuration(double sunset, double sunrise) {
    var diff = sunrise - sunset;
    if (diff <= 0) diff += 24;
    return diff;
  }

  double? _sunAngleTime(double jd, double angle, {required bool ccw}) {
    final noon = _midDay(jd + 0.5);
    final decl = _declination(jd + 0.5);
    final latRad = latitude * _dtr;
    final num = -math.sin(angle * _dtr) -
        math.sin(decl * _dtr) * math.sin(latRad);
    final den = math.cos(decl * _dtr) * math.cos(latRad);
    if (den.abs() < 1e-9) return null;
    final x = num / den;
    if (x > 1 || x < -1) return null;
    final t = math.acos(x) / _dtr / 15.0;
    return noon + (ccw ? -t : t);
  }

  double? _asrTime(double jd, double factor) {
    final decl = _declination(jd + 0.5);
    final angle = -math.atan(
                1.0 /
                    (factor +
                        math.tan((latitude - decl).abs() * _dtr))) /
            _dtr;
    return _sunAngleTime(jd, angle, ccw: false);
  }

  double _midDay(double jd) {
    final pos = _sunPosition(jd);
    return _fixHour(12 - pos.$2);
  }

  double _declination(double jd) => _sunPosition(jd).$1;

  (double, double) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
        q + 1.915 * math.sin(g * _dtr) + 0.020 * math.sin(2 * g * _dtr));
    final e = 23.439 - 0.00000036 * d;
    var ra = math.atan2(
                math.cos(e * _dtr) * math.sin(l * _dtr),
                math.cos(l * _dtr)) /
            _dtr /
            15.0;
    ra = _fixHour(ra);
    final decl = math.asin(math.sin(e * _dtr) * math.sin(l * _dtr)) / _dtr;
    final eqt = q / 15.0 - ra;
    return (decl, eqt);
  }

  static double _julian(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floorToDouble();
    final b = 2 - a + (a / 4).floorToDouble();
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  static double _fixAngle(double a) => a - 360.0 * (a / 360.0).floorToDouble();

  static double _fixHour(double a) {
    var v = a - 24.0 * (a / 24.0).floorToDouble();
    if (v < 0) v += 24;
    return v;
  }
}

const double _dtr = math.pi / 180.0;

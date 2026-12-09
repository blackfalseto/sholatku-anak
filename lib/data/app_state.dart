import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/cities.dart';
import '../core/fasting.dart';
import '../core/hijri_date.dart';
import '../core/prayer_times.dart';
import 'models.dart';

class KidBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String image;
  final bool unlocked;

  const KidBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.image,
    required this.unlocked,
  });
}

class AppState extends ChangeNotifier {
  static const _prefsKey = 'sholatku.data.v1';

  SharedPreferences? _prefs;
  AppData data = AppData();
  bool loaded = false;

  /// Ujian/grader (mis. home test) memakai data tanpa preferensi.
  AppState({AppData? initialData}) {
    if (initialData != null) data = initialData;
  }

  Future<void> load() async {
    if (loaded) return;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Plugin tidak tersedia (mis. di unit test): jalan tanpa penyimpanan.
      _prefs = null;
    }
    final raw = _prefs?.getString(_prefsKey);
    if (raw != null) {
      try {
        data = AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Data korup: mulai bersih, jangan sampai crash.
        data = AppData();
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    data.pruneOldEntries();
    await _prefs?.setString(_prefsKey, jsonEncode(data.toJson()));
  }

  bool get onboarded => data.name.trim().isNotEmpty;

  City get city => cityById(data.cityId);
  CalcMethod get method {
    for (final m in CalcMethod.values) {
      if (m.name == data.methodId) return m;
    }
    return CalcMethod.kemenag;
  }

  PrayerTimes get prayerTimes => PrayerTimes(
        latitude: city.latitude,
        longitude: city.longitude,
        timezoneHours: city.timezoneHours,
        settings: method.settings,
  );

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Map<String, DateTime> timesFor(DateTime date) => prayerTimes.forDate(date);

  Map<String, DateTime> get todayTimes => timesFor(today);

  HijriInfo hijriFor(DateTime date) =>
      HijriInfo.fromDate(date, offsetDays: data.hijriOffset);

  HijriInfo get todayHijri => hijriFor(today);

  DayLog logFor(DateTime date) =>
      data.logs[dateKey(date)] ?? const DayLog();

  bool isPrayerDone(String prayerKey, DateTime date) =>
      logFor(date).prayers.contains(prayerKey);

  void togglePrayer(String prayerKey, DateTime date) {
    final key = dateKey(date);
    final current = logFor(date);
    final prayers = Set<String>.from(current.prayers);
    if (!prayers.remove(prayerKey)) prayers.add(prayerKey);
    data.logs[key] = current.copyWith(prayers: prayers);
    _persist();
    notifyListeners();
  }

  bool isFasting(DateTime date) => logFor(date).fasting;

  FastingMode fastingModeFor(DateTime date) => logFor(date).fastingMode;

  void setFastingMode(DateTime date, FastingMode mode) {
    data.logs[dateKey(date)] = logFor(date).copyWith(fastingMode: mode);
    _persist();
    notifyListeners();
  }

  void toggleFasting(DateTime date) {
    final current = logFor(date).fastingMode;
    setFastingMode(
      date,
      current == FastingMode.full ? FastingMode.none : FastingMode.full,
    );
  }

  int starsFor(DateTime date) {
    final log = logFor(date);
    final complete = kObligatoryPrayers.every(log.prayers.contains);
    var stars = log.prayers.length;
    if (complete) stars += 2;
    if (log.fastingMode == FastingMode.full) stars += 3;
    if (log.fastingMode == FastingMode.half) stars += 1;
    return stars;
  }

  int get todayStars => starsFor(today);

  int get totalStars {
    var sum = 0;
    data.logs.forEach((key, _) {
      sum += starsFor(dateFromKey(key));
    });
    return sum;
  }

  int get totalPrayers {
    var sum = 0;
    data.logs.forEach((_, log) => sum += log.prayers.length);
    return sum;
  }

  int get totalFastingDays {
    var sum = 0;
    data.logs.forEach((_, log) {
      if (log.fastingMode == FastingMode.full) sum++;
    });
    return sum;
  }

  /// Streak berturut-turut hari dengan 5 sholat lengkap.
  int get completeStreak {
    var streak = 0;
    var day = today;
    // Hari ini belum lengkap tetap tidak memutus streak kemarin.
    final todayComplete = kObligatoryPrayers.every(logFor(today).prayers.contains);
    if (!todayComplete) day = today.subtract(const Duration(days: 1));
    for (var i = 0; i < 3650; i++) {
      if (kObligatoryPrayers.every(logFor(day).prayers.contains)) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  /// Streak puasa berturut-turut.
  int get fastingStreak {
    var streak = 0;
    var day = today;
    for (var i = 0; i < 3650; i++) {
      if (logFor(day).fasting) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int get level => (totalStars / 10).floor() + 1;

  String get levelTitle {
    if (totalStars >= 100) return 'Bintang Emas';
    if (totalStars >= 60) return 'Bintang Juara';
    if (totalStars >= 30) return 'Bintang Hebat';
    if (totalStars >= 10) return 'Bintang Ceria';
    return 'Bintang Kecil';
  }

  String get levelEmoji {
    if (totalStars >= 100) return '🏆';
    if (totalStars >= 60) return '🌟';
    if (totalStars >= 30) return '🌙';
    if (totalStars >= 10) return '✨';
    return '⭐';
  }

  List<KidBadge> get badges {
    final subuhStreak = _longestPrayerStreak('fajr');
    final ramadanFasts = _ramadanFastingDays;
    return [
      KidBadge(
        id: 'first_star',
        title: 'Bintang Pertama',
        description: 'Kumpulkan 10 bintang',
        icon: Icons.star_rounded,
        image: 'assets/icons/badge_first_star.png',
        unlocked: totalStars >= 10,
      ),
      KidBadge(
        id: 'subuh_hebat',
        title: 'Sahabat Subuh',
        description: 'Subuh 3 hari berturut',
        icon: Icons.wb_twilight_rounded,
        image: 'assets/icons/badge_fajr.png',
        unlocked: subuhStreak >= 3,
      ),
      KidBadge(
        id: 'puasa_perdana',
        title: 'Puasa Perdana',
        description: 'Puasa 1 hari penuh',
        icon: Icons.nights_stay_rounded,
        image: 'assets/icons/badge_fasting.png',
        unlocked: totalFastingDays >= 1,
      ),
      KidBadge(
        id: 'sepekan_hebat',
        title: 'Sepekan Hebat',
        description: '7 hari sholat lengkap',
        icon: Icons.military_tech_rounded,
        image: 'assets/icons/badge_week.png',
        unlocked: completeStreak >= 7,
      ),
      KidBadge(
        id: 'ramadan_10',
        title: 'Ramadan 10 Hari',
        description: 'Puasa 10 hari Ramadan',
        icon: Icons.mosque_rounded,
        image: 'assets/icons/badge_ramadan.png',
        unlocked: ramadanFasts >= 10,
      ),
      KidBadge(
        id: 'bintang_emas',
        title: 'Bintang Emas',
        description: 'Kumpulkan 100 bintang',
        icon: Icons.emoji_events_rounded,
        image: 'assets/icons/badge_gold.png',
        unlocked: totalStars >= 100,
      ),
    ];
  }

  int _longestPrayerStreak(String prayerKey) {
    var best = 0;
    var run = 0;
    var day = today;
    for (var i = 0; i < 365; i++) {
      if (logFor(day).prayers.contains(prayerKey)) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
      day = day.subtract(const Duration(days: 1));
    }
    return best;
  }

  int get _ramadanFastingDays {
    var sum = 0;
    data.logs.forEach((key, log) {
      if (!log.fasting) return;
      final date = dateFromKey(key);
      if (hijriFor(date).isRamadan) sum++;
    });
    return sum;
  }

  Future<void> saveProfile({
    required String name,
    required String cityId,
    required String methodId,
    required int hijriOffset,
  }) async {
    data.name = name.trim();
    data.cityId = cityId;
    data.methodId = methodId;
    data.hijriOffset = hijriOffset;
    await _persist();
    notifyListeners();
  }

  Future<void> resetAll() async {
    data = AppData(
      name: data.name,
      cityId: data.cityId,
      methodId: data.methodId,
      hijriOffset: data.hijriOffset,
    );
    await _persist();
    notifyListeners();
  }
}

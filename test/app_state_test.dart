import 'package:flutter_test/flutter_test.dart';
import 'package:sholatku/core/prayer_times.dart';
import 'package:sholatku/data/app_state.dart';
import 'package:sholatku/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('State dan bintang', () {
    test('Satu hari penuh + puasa memberi 10 bintang', () {
      final state = AppState(
        initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
      );
      state.load().ignore();
      final today = state.today;
      for (final key in kObligatoryPrayers) {
        state.togglePrayer(key, today);
      }
      expect(state.todayStars, 7); // 5 sholat + 2 bonus
      state.toggleFasting(today);
      expect(state.todayStars, 10);
      expect(state.totalStars, 10);
      expect(state.completeStreak, 1);
    });

    test('Bintang tidak dihitung ganda', () {
      final state = AppState(
        initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
      );
      state.load().ignore();
      final today = state.today;
      state.togglePrayer('fajr', today);
      state.togglePrayer('fajr', today);
      expect(state.todayStars, 0);
    });

    test('Profil tersimpan dan metode terbaca', () async {
      final state = AppState(
        initialData: AppData(name: 'Bima', cityId: 'bandung'),
      );
      await state.load();
      expect(state.onboarded, isTrue);
      expect(state.city.name, 'Bandung');
      expect(state.method, CalcMethod.kemenag);

      await state.saveProfile(
        name: 'Bima',
        cityId: 'makassar',
        methodId: 'ummAlQura',
        hijriOffset: 1,
      );
      expect(state.city.timezoneLabel, 'WITA');
      expect(state.method, CalcMethod.ummAlQura);
    });

    test('Lencana terbuka sesuai capaian', () async {
      final state = AppState(
        initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
      );
      await state.load();
      final today = state.today;
      for (final key in kObligatoryPrayers) {
        state.togglePrayer(key, today);
      }
      state.toggleFasting(today);
      final badges = state.badges;
      expect(badges.firstWhere((b) => b.id == 'puasa_perdana').unlocked,
          isTrue);
      expect(badges.firstWhere((b) => b.id == 'bintang_emas').unlocked,
          isFalse);
    });

    test('Streak hari sebelumnya dihitung', () async {
      final state = AppState(
        initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
      );
      await state.load();
      final yesterday = state.today.subtract(const Duration(days: 1));
      for (final key in kObligatoryPrayers) {
        state.togglePrayer(key, yesterday);
      }
      expect(state.completeStreak, 1);
      for (final key in kObligatoryPrayers) {
        state.togglePrayer(key, yesterday);
      }
      expect(state.completeStreak, 0);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sholatku/data/app_state.dart';
import 'package:sholatku/data/models.dart';
import 'package:sholatku/main.dart';
import 'package:sholatku/ui/app_shell.dart';
import 'package:sholatku/ui/settings_page.dart';

Finder navItem(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Semua tab bisa dibuka tanpa error layout', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
    );
    await state.load();

    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(state: state, child: MaterialApp(home: const AppShell())),
    );
    await tester.pump(const Duration(milliseconds: 250));

    for (final label in ['Jadwal', 'Puasa', 'Bintang']) {
      await tester.tap(navItem(label));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull,
          reason: 'Tab $label menimbulkan error layout');
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('Pengaturan tampil dan menyimpan perubahan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
    );
    await state.load();

    await tester.pumpWidget(
      AppScope(state: state, child: const MaterialApp(home: SettingsPage())),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Perhitungan waktu'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Naikkan koreksi hijriah satu hari lalu simpan.
    final plus = find.byIcon(Icons.add_circle_outline_rounded);
    await tester.ensureVisible(plus);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(plus);
    await tester.pump();

    final save = find.text('Simpan Pengaturan');
    await tester.ensureVisible(save);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(save);
    await tester.pump(const Duration(milliseconds: 200));

    expect(state.data.hijriOffset, 1);
    expect(find.text('Tersimpan ✓'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

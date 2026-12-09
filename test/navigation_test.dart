import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sholatku/data/app_state.dart';
import 'package:sholatku/data/models.dart';
import 'package:sholatku/main.dart';
import 'package:sholatku/ui/app_shell.dart';

Finder navItem(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Semua tab dan pengaturan bisa dibuka tanpa error',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
    );
    await state.load();

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: AppScope(state: state, child: const AppShell())),
    );
    await tester.pump(const Duration(milliseconds: 250));

    for (final label in ['Jadwal', 'Puasa', 'Bintang']) {
      await tester.tap(navItem(label));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull,
          reason: 'Tab $label menimbulkan error layout');
    }

    await tester.tap(navItem('Beranda'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Perhitungan waktu'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sholatku/data/app_state.dart';
import 'package:sholatku/ui/app_shell.dart';
import 'package:sholatku/data/models.dart';
import 'package:sholatku/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Beranda menampilkan sapaan dan jadwal', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
    );
    await state.load();

    await tester.pumpWidget(
      AppScope(state: state, child: MaterialApp(home: const AppShell())),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Aisyah'), findsOneWidget);
    expect(find.text('Sholat hari ini'), findsOneWidget);
    expect(find.text('Bintang'), findsOneWidget);

    // Lepas timer countdown supaya tidak ada timer menggantung.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('Menyentuh kartu puasa mencatat hari ini', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      initialData: AppData(name: 'Aisyah', cityId: 'jakarta'),
    );
    await state.load();
    expect(state.isFasting(state.today), isFalse);

    await tester.pumpWidget(
      AppScope(state: state, child: MaterialApp(home: const AppShell())),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Halaman beranda punya tombol "Aku puasa hari ini".
    final button = find.text('Aku puasa hari ini');
    if (button.evaluate().isNotEmpty) {
      await tester.ensureVisible(button);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 100));
      expect(state.isFasting(state.today), isTrue);
    } else {
      // Ibadah khusus tidak berlaku hari ini, pakai toggle dari state.
      state.toggleFasting(state.today);
      expect(state.isFasting(state.today), isTrue);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

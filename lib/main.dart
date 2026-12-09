import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'data/app_state.dart';
import 'ui/app_shell.dart';
import 'ui/onboarding.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SholatkuApp());
}

class SholatkuApp extends StatefulWidget {
  const SholatkuApp({super.key});

  @override
  State<SholatkuApp> createState() => _SholatkuAppState();
}

class _SholatkuAppState extends State<SholatkuApp> {
  late final AppState _state;
  late final Future<void> _bootstrap;

  @override
  void initState() {
    super.initState();
    _state = AppState();
    _bootstrap = _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AppScope harus berada DI ATAS Navigator supaya halaman yang dibuka
    // lewat Navigator.push (mis. Pengaturan) tetap bisa membacanya.
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Sholatyuknak',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: FutureBuilder<void>(
          future: _bootstrap,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _SplashScreen();
            }
            return AnimatedBuilder(
              animation: _state,
              builder: (context, _) {
                if (!_state.onboarded) return const OnboardingPage();
                return const AppShell();
              },
            );
          },
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.mint, AppColors.skySoft],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mosque_rounded, size: 64, color: AppColors.teal),
              SizedBox(height: 16),
              Text(
                'Sholatyuknak',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menyediakan [AppState] ke seluruh widget tanpa paket tambahan.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di atas widget ini');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<AppScope>();
    return (element!.widget as AppScope).notifier!;
  }
}

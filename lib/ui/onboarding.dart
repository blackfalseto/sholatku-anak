import 'package:flutter/material.dart';

import '../core/cities.dart';
import '../core/theme.dart';
import '../main.dart' show AppScope;
import 'city_picker.dart';
import 'widgets.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pages = PageController();
  final TextEditingController _name = TextEditingController();
  City _city = kCities.first;
  int _step = 0;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Isi nama panggilanmu dulu ya');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await AppScope.read(context).saveProfile(
      name: _name.text,
      cityId: _city.id,
      methodId: 'kemenag',
      hijriOffset: 0,
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        colors: const [Color(0xFFE9F8F1), Color(0xFFDDF0FB)],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: _step == 0
                    ? const SizedBox(height: 40)
                    : TextButton(
                        onPressed: () {
                          setState(() => _step = 0);
                          _pages.animateToPage(0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut);
                        },
                        child: const Text('Kembali',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkSoft)),
                      ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) => setState(() => _step = index),
                  children: [
                    _WelcomePage(onNext: () {
                      _pages.nextPage(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOut);
                    }),
                    _ProfilePage(
                      nameController: _name,
                      city: _city,
                      error: _error,
                      saving: _saving,
                      onPickCity: () async {
                        final picked = await showCityPicker(context);
                        if (picked != null) setState(() => _city = picked);
                      },
                      onFinish: _finish,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (index) {
                  final active = index == _step;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.teal : AppColors.locked,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;

  const _WelcomePage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 112,
          height: 112,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.mint,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.teal.withOpacity(0.2),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Image.asset('assets/icons/nav_fasting.png'),
        ),
        const SizedBox(height: 18),
        const Text(
          'Sholatyuknak',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Teman kecilmu untuk rajin sholat,\nsemangat puasa, dan mengumpulkan bintang.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 26),
        const _Feature(
            image: 'assets/icons/nav_schedule.png',
            text: 'Jadwal sholat sesuai kotamu'),
        const _Feature(
            image: 'assets/icons/nav_stars.png',
            text: 'Centang sholat, kumpulkan bintang'),
        const _Feature(
            image: 'assets/icons/nav_fasting.png',
            text: 'Catat puasa Ramadan & sunnah'),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onNext,
            child: const Text('Ayo Mulai'),
          ),
        ),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  final String image;
  final String text;

  const _Feature({required this.image, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(image),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  final TextEditingController nameController;
  final City city;
  final String? error;
  final bool saving;
  final VoidCallback onPickCity;
  final VoidCallback onFinish;

  const _ProfilePage({
    required this.nameController,
    required this.city,
    required this.error,
    required this.saving,
    required this.onPickCity,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          const Center(
            child: KidMascot(size: 72),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kenalan dulu, yuk!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Aku mau panggil kamu siapa?',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 16,
            decoration: InputDecoration(
              labelText: 'Nama panggilan',
              hintText: 'Contoh: Aisyah',
              prefixIcon: const Icon(Icons.child_care_rounded),
              errorText: error,
              counterStyle: const TextStyle(color: AppColors.inkSoft),
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            onTap: onPickCity,
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded,
                    color: AppColors.teal, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kota',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkSoft)),
                      const SizedBox(height: 2),
                      Text(
                        '${city.name}, ${city.province}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.inkSoft),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Jadwal sholat dihitung dari lokasi ini (${city.timezoneLabel}).',
            style: kCaptionStyle,
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: saving ? null : onFinish,
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white),
                  )
                : const Text('Simpan & Mulai'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Semua data tersimpan di HP kamu. Tanpa iklan, tanpa akun.',
            textAlign: TextAlign.center,
            style: kCaptionStyle,
          ),
        ],
      ),
    );
  }
}

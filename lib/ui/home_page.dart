import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/content.dart';
import '../core/fasting.dart';
import '../core/hijri_date.dart';
import '../core/next_prayer.dart';
import '../core/theme.dart';
import '../data/app_state.dart';
import '../main.dart' show AppScope;
import 'settings_page.dart';
import 'widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.today;
    final hijri = state.todayHijri;
    final times = state.todayTimes;
    final tomorrowTimes = state.timesFor(today.add(const Duration(days: 1)));
    final next = nextPrayer(
      today: times,
      tomorrow: tomorrowTimes,
      now: DateTime.now(),
    );
    final fasting = fastingInfoFor(today, hijri);
    final tip = tipForDay(today);

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
        children: [
          _Header(name: state.data.name, hijri: hijri, city: state.city.name),
          const SizedBox(height: 16),
          if (next != null) _NextPrayerCard(info: next),
          const SizedBox(height: 20),
          _PrayerSection(today: today),
          const SizedBox(height: 18),
          _FastingSection(
            fasting: fasting,
            today: today,
            mode: state.fastingModeFor(today),
          ),
          const SizedBox(height: 18),
          _LevelCard(state: state),
          const SizedBox(height: 18),
          MascotBubble(message: '${tip['text']}\n\n· ${tip['source']}'),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final HijriInfo hijri;
  final String city;

  const _Header({required this.name, required this.hijri, required this.city});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.mint,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
          child: Image.asset('assets/icons/nav_profile.png'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Assalamu\'alaikum,',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                ),
              ),
              Text(
                '$name! 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.place_rounded,
                      size: 12, color: AppColors.inkSoft),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      '$city · ${hijri.shortLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kCaptionStyle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Image.asset(
                'assets/icons/nav_settings.png',
                width: 26,
                height: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NextPrayerCard extends StatefulWidget {
  final NextPrayerInfo info;

  const _NextPrayerCard({required this.info});

  @override
  State<_NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<_NextPrayerCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final info = widget.info;
    final left = info.timeLeft(now);
    final progress = info.progress(now);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8CE0C3), Color(0xFF4ECB9E)],
        ),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withOpacity(0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Sholat Berikutnya',
                  style: TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(kPrayerIcon[info.key] ?? kPrayerIcon['fajr']!),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  info.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  formatClock(info.time),
                  style: const TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.timer_outlined, size: 14, color: Colors.white),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  left.isNegative
                      ? 'Sudah masuk waktunya, yuk sholat!'
                      : '${countdownLabel(left)} lagi! Yuk bersiap 🌙',
                  maxLines: 2,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          KidProgress(
            value: progress,
            color: Colors.white,
            track: Colors.white.withOpacity(0.35),
            height: 10,
          ),
        ],
      ),
    );
  }
}

class _PrayerSection extends StatelessWidget {
  final DateTime today;

  const _PrayerSection({required this.today});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final times = state.todayTimes;
    final done = kPrayerKeys.where((k) => state.isPrayerDone(k, today)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Sholat Hari Ini', style: kTitleStyle),
            ),
            Pill(label: '$done/5', icon: Icons.check_rounded),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final key in kPrayerKeys)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: key == kPrayerKeys.last ? 0 : 7),
                  child: _PrayerCard(
                    prayerKey: key,
                    time: times[key],
                    done: state.isPrayerDone(key, today),
                    onTap: () => state.togglePrayer(key, today),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Sentuh kartunya kalau sudah sholat ya!',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}

class _PrayerCard extends StatefulWidget {
  final String prayerKey;
  final DateTime? time;
  final bool done;
  final VoidCallback onTap;

  const _PrayerCard({
    required this.prayerKey,
    required this.time,
    required this.done,
    required this.onTap,
  });

  @override
  State<_PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<_PrayerCard> {
  bool _burst = false;

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap();
    if (!widget.done) setState(() => _burst = true);
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.done;
    final tileColor =
        kPrayerTileColor[widget.prayerKey] ?? AppColors.mint;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            decoration: BoxDecoration(
              color: done ? Colors.white : tileColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: done ? AppColors.teal : Colors.white,
                width: done ? 2.5 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.tealDark.withOpacity(done ? 0.16 : 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.asset(
                  kPrayerIcon[widget.prayerKey] ?? kPrayerIcon['dhuhr']!,
                  height: 34,
                  width: 34,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kPrayerShort[widget.prayerKey] ?? widget.prayerKey,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.time == null ? '--:--' : formatClock(widget.time!),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkSoft,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.teal : Colors.white,
                    border: Border.all(
                      color: done ? AppColors.teal : AppColors.border,
                      width: 1.6,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: done ? Colors.white : AppColors.border,
                  ),
                ),
              ],
            ),
          ),
          if (_burst)
            Positioned(
              top: -4,
              child: StarBurst(
                onDone: () {
                  if (mounted) setState(() => _burst = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _FastingSection extends StatelessWidget {
  final FastingInfo fasting;
  final DateTime today;
  final FastingMode mode;

  const _FastingSection({
    required this.fasting,
    required this.today,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final active = mode != FastingMode.none;

    return SoftCard(
      padding: const EdgeInsets.all(16),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: fasting.kind == FastingKind.none
                      ? AppColors.mint
                      : AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  fasting.kind == FastingKind.none
                      ? 'assets/icons/act_sahur.png'
                      : 'assets/icons/act_full_fast.png',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fasting.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      fasting.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: kCaptionStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: active ? AppColors.mint : AppColors.amber,
                foregroundColor:
                    active ? AppColors.tealDark : const Color(0xFF4A3000),
                minimumSize: const Size(0, 50),
              ),
              onPressed: () {
                HapticFeedback.mediumImpact();
                state.setFastingMode(
                  today,
                  active ? FastingMode.none : FastingMode.full,
                );
              },
              child: Text(
                active ? 'Alhamdulillah, aku berpuasa!' : 'Aku Puasa Hari Ini!',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ModeChip(
                  label: 'Puasa Penuh',
                  image: 'assets/icons/act_full_fast.png',
                  selected: mode == FastingMode.full,
                  onTap: () => state.setFastingMode(today, FastingMode.full),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ModeChip(
                  label: 'Setengah Hari',
                  image: 'assets/icons/act_half_fast.png',
                  selected: mode == FastingMode.half,
                  badge: 'latihan',
                  onTap: () => state.setFastingMode(today, FastingMode.half),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.skySoft,
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/icons/nav_stars.png'),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Anak hebat boleh belajar puasa setengah hari dulu lho!',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final String image;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.mint : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.teal : AppColors.border,
                width: selected ? 2.5 : 1.6,
              ),
            ),
            child: Row(
              children: [
                Image.asset(image, width: 24, height: 24),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? AppColors.tealDark : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -7,
              right: 4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.sky,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final AppState state;

  const _LevelCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final intoLevel = state.totalStars % 10;
    return SoftCard(
      color: AppColors.amberSoft,
      borderColor: const Color(0xFFFFE2A6),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset('assets/icons/badge_first_star.png',
                  width: 42, height: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.levelTitle} · Level ${state.level}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '${state.totalStars} bintang terkumpul',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.amberDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          KidProgress(value: intoLevel / 10),
          const SizedBox(height: 6),
          Text(
            'Kurang ${10 - intoLevel} ⭐ lagi untuk Level ${state.level + 1}!',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.amberDeep,
            ),
          ),
        ],
      ),
    );
  }
}

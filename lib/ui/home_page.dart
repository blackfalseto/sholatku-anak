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
    final now = DateTime.now();
    final next = nextPrayer(today: times, tomorrow: tomorrowTimes, now: now);
    final fasting = fastingInfoFor(today, hijri);
    final tip = tipForDay(today);

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _Header(name: state.data.name, hijri: hijri, city: state.city.name),
          const SizedBox(height: 18),
          if (next != null) _NextPrayerCard(info: next),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(child: Text('Sholat hari ini', style: kTitleStyle)),
              Pill(
                label: '${state.logFor(today).prayers.length}/5',
                icon: Icons.check_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _PrayerRow(today: today),
          const SizedBox(height: 18),
          _FastingCard(fasting: fasting, done: state.isFasting(today), today: today),
          const SizedBox(height: 18),
          MascotBubble(
            message: '${tip['text']}\n\n· ${tip['source']}',
          ),
          const SizedBox(height: 18),
          _StarsCard(state: state),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Assalamu\'alaikum,',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on_rounded,
                      size: 13, color: AppColors.inkSoft),
                  const SizedBox(width: 3),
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
        const SizedBox(width: 8),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Pengaturan',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
            icon: const Icon(Icons.settings_rounded, color: AppColors.ink),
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
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.teal, AppColors.tealDark],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDark.withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Sholat berikutnya',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  kPrayerIcons[info.key] ?? Icons.mosque_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  info.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
              ),
              Text(
                formatClock(info.time),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.timer_outlined,
                  size: 15, color: Colors.white70),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  left.isNegative
                      ? 'Sudah masuk waktunya'
                      : '${countdownLabel(left)} lagi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                clockCountdown(left),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(AppColors.amber),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Waktu sekarang ${formatClock(now)}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final DateTime today;

  const _PrayerRow({required this.today});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final times = state.todayTimes;
    return Row(
      children: [
        for (final key in kPrayerKeys)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  right: key == kPrayerKeys.last ? 0 : 8),
              child: _PrayerTile(
                prayerKey: key,
                time: times[key],
                done: state.isPrayerDone(key, today),
                onTap: () => state.togglePrayer(key, today),
              ),
            ),
          ),
      ],
    );
  }
}

class _PrayerTile extends StatefulWidget {
  final String prayerKey;
  final DateTime? time;
  final bool done;
  final VoidCallback onTap;

  const _PrayerTile({
    required this.prayerKey,
    required this.time,
    required this.done,
    required this.onTap,
  });

  @override
  State<_PrayerTile> createState() => _PrayerTileState();
}

class _PrayerTileState extends State<_PrayerTile> {
  bool _burst = false;

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap();
    if (!widget.done) {
      setState(() => _burst = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.done;
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: done ? AppColors.teal : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: done ? AppColors.teal : AppColors.locked,
                width: 1.5,
              ),
              boxShadow: done
                  ? [
                      BoxShadow(
                        color: AppColors.teal.withOpacity(0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                if (done)
                  Icon(
                    kPrayerIcons[widget.prayerKey] ?? Icons.mosque_rounded,
                    color: Colors.white,
                    size: 24,
                  )
                else
                  PrayerIcon(prayerKey: widget.prayerKey, size: 34),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kPrayerShort[widget.prayerKey] ?? widget.prayerKey,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: done ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.time == null ? '--:--' : formatClock(widget.time!),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: done ? Colors.white70 : AppColors.inkSoft,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
                    color: done
                        ? Colors.white
                        : AppColors.locked.withOpacity(0.5),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: done ? AppColors.teal : Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (_burst)
            Positioned(
              top: 0,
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

IconData _fastingIcon(FastingKind kind) {
  switch (kind) {
    case FastingKind.ramadan:
      return Icons.nights_stay_rounded;
    case FastingKind.ayyamulBidh:
      return Icons.brightness_6_rounded;
    case FastingKind.monday:
    case FastingKind.thursday:
    case FastingKind.sunnah:
      return Icons.wb_sunny_outlined;
    case FastingKind.none:
      return Icons.eco_outlined;
  }
}

class _FastingCard extends StatelessWidget {
  final FastingInfo fasting;
  final bool done;
  final DateTime today;

  const _FastingCard({
    required this.fasting,
    required this.done,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return SoftCard(
      color: done ? AppColors.mint : Colors.white,
      borderColor: done ? AppColors.teal.withOpacity(0.4) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: _fastingIcon(fasting.kind),
                color: fasting.kind == FastingKind.none
                    ? AppColors.inkSoft
                    : AppColors.teal,
                size: 42,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fasting.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        )),
                    const SizedBox(height: 2),
                    Text(fasting.subtitle, style: kCaptionStyle),
                  ],
                ),
              ),
              if (fasting.kind == FastingKind.ramadan)
                const Pill(
                  label: 'Ramadan',
                  background: AppColors.amberSoft,
                  foreground: const Color(0xFF8A5A00),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: done
                ? OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      state.toggleFasting(today);
                    },
                    icon: const Icon(Icons.check_circle_rounded, size: 20),
                    label: const Text('Alhamdulillah, aku puasa'),
                  )
                : FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.amber,
                      foregroundColor: const Color(0xFF4A3000),
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      state.toggleFasting(today);
                    },
                    icon: const Icon(Icons.wb_sunny_rounded, size: 20),
                    label: const Text('Aku puasa hari ini'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StarsCard extends StatelessWidget {
  final AppState state;

  const _StarsCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.amberSoft,
      borderColor: AppColors.amber.withOpacity(0.35),
      child: Row(
        children: [
          IconBadge(icon: Icons.star_rounded, color: const Color(0xFFB45309), size: 40, background: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.totalStars} bintang terkumpul',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Hari ini +${state.todayStars} · streak ${state.completeStreak} hari',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF7A5A12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Pill(
            label: state.levelTitle,
            background: Colors.white,
            foreground: const Color(0xFF8A5A00),
          ),
        ],
      ),
    );
  }
}

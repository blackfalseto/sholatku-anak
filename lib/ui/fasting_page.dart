import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/fasting.dart';
import '../core/hijri_date.dart';
import '../core/theme.dart';
import '../data/app_state.dart';
import '../main.dart' show AppScope;
import 'widgets.dart';

class FastingPage extends StatelessWidget {
  const FastingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.today;
    final hijri = state.todayHijri;
    final info = fastingInfoFor(today, hijri);
    final mode = state.fastingModeFor(today);
    final suggestions = fastingSuggestions(
      today,
      days: 21,
      hijriOffset: state.data.hijriOffset,
    );

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
        children: [
          Row(
            children: [
              Image.asset('assets/icons/nav_fasting.png',
                  width: 40, height: 40),
              const SizedBox(width: 10),
              const Expanded(child: Text('Puasa', style: kTitleStyle)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Pill(
                    label: hijri.shortLabel,
                    icon: Icons.nights_stay_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _TodayFastingCard(
            info: info,
            hijri: hijri,
            mode: mode,
            today: today,
            state: state,
          ),
          const SizedBox(height: 16),
          _StatsRow(state: state),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(Icons.event_available_rounded,
                  size: 18, color: AppColors.tealDark),
              SizedBox(width: 6),
              Expanded(
                child: Text('Puasa Sunnah Terdekat', style: kSectionStyle,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Column(
              children: [
                for (final suggestion in suggestions.take(5))
                  _SuggestionRow(suggestion: suggestion),
                if (suggestions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada jadwal puasa sunnah terdekat.',
                        style: kBodyStyle),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 18, color: AppColors.tealDark),
              SizedBox(width: 6),
              Expanded(
                child: Text('Kenali Puasa Kita', style: kSectionStyle,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            icon: Icons.nights_stay_rounded,
            title: 'Puasa Ramadan',
            body: 'Wajib bagi yang sudah baligh dan mampu. Dari terbit fajar '
                'sampai terbenam matahari.',
            color: AppColors.skySoft,
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            icon: Icons.wb_twilight_rounded,
            title: 'Puasa Senin & Kamis',
            body: 'Sunnah yang rutin dilakukan Nabi ﷺ. Boleh dipilih salah satu '
                'atau keduanya.',
            color: AppColors.mint,
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            icon: Icons.brightness_6_rounded,
            title: 'Puasa Ayyamul Bidh',
            body: 'Puasa pada tanggal 13, 14, dan 15 setiap bulan hijriah, '
                'kecuali hari yang dilarang berpuasa.',
            color: AppColors.amberSoft,
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 18, color: AppColors.tealDark),
              SizedBox(width: 6),
              Expanded(
                child: Text('Riwayat Puasa', style: kSectionStyle,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _FastingHistory(state: state),
        ],
      ),
    );
  }
}

class _TodayFastingCard extends StatelessWidget {
  final FastingInfo info;
  final HijriInfo hijri;
  final FastingMode mode;
  final DateTime today;
  final AppState state;

  const _TodayFastingCard({
    required this.info,
    required this.hijri,
    required this.mode,
    required this.today,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final active = mode != FastingMode.none;
    return SoftCard(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE6A8), Color(0xFFFFC94A)],
      ),
      borderColor: const Color(0xFFFFD978),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset(
                  mode == FastingMode.half
                      ? 'assets/icons/act_half_fast.png'
                      : 'assets/icons/act_full_fast.png',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      info.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7A5C10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ModeButton(
                  label: 'Puasa Penuh',
                  image: 'assets/icons/act_full_fast.png',
                  selected: mode == FastingMode.full,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    state.setFastingMode(
                      today,
                      mode == FastingMode.full
                          ? FastingMode.none
                          : FastingMode.full,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ModeButton(
                  label: 'Setengah Hari',
                  image: 'assets/icons/act_half_fast.png',
                  selected: mode == FastingMode.half,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    state.setFastingMode(
                      today,
                      mode == FastingMode.half
                          ? FastingMode.none
                          : FastingMode.half,
                    );
                  },
                ),
              ),
            ],
          ),
          if (hijri.isRamadan) ...[
            const SizedBox(height: 14),
            KidProgress(
              value: hijri.day / 30,
              color: Colors.white,
              track: Colors.white.withOpacity(0.45),
            ),
            const SizedBox(height: 6),
            Text(
              'Ramadan hari ke-${hijri.day} · total puasa penuh kamu '
              '${state.totalFastingDays} hari',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF7A5C10),
              ),
            ),
          ],
          if (active) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      size: 18, color: AppColors.amberDeep),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      mode == FastingMode.full
                          ? 'Hebat! Puasa penuh hari ini tercatat.'
                          : 'Bagus! Latihan puasa setengah hari tercatat.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.teal : Colors.white,
            width: selected ? 2.5 : 1.6,
          ),
        ),
        child: Row(
          children: [
            Image.asset(image, width: 26, height: 26),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  size: 17, color: AppColors.teal),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AppState state;

  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            image: 'assets/icons/act_full_fast.png',
            value: '${state.totalFastingDays}',
            label: 'puasa penuh',
            color: AppColors.amberSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatBox(
            image: 'assets/icons/badge_fasting.png',
            value: '${state.fastingStreak}',
            label: 'streak puasa',
            color: AppColors.skySoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatBox(
            image: 'assets/icons/nav_stars.png',
            value: '${state.totalStars}',
            label: 'bintang',
            color: AppColors.mint,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String image;
  final String value;
  final String label;
  final Color color;

  const _StatBox({
    required this.image,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: color,
      borderColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Column(
        children: [
          Image.asset(image, width: 30, height: 30),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final FastingSuggestion suggestion;

  const _SuggestionRow({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final date = suggestion.date;
    final isMonday = date.weekday == DateTime.monday;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isMonday ? AppColors.mint : AppColors.amberSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(
              suggestion.info.kind == FastingKind.ayyamulBidh
                  ? 'assets/icons/act_half_fast.png'
                  : 'assets/icons/act_full_fast.png',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weekdayName(date)}, ${formatDateShortId(date)}',
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                Text(suggestion.info.title, style: kCaptionStyle),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${suggestion.hijri.day} ${suggestion.hijri.monthName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: kCaptionStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: color,
      borderColor: Colors.white,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: AppColors.tealDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                      fontSize: 12.5, height: 1.45, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FastingHistory extends StatelessWidget {
  final AppState state;

  const _FastingHistory({required this.state});

  @override
  Widget build(BuildContext context) {
    final modes = <DateTime, FastingMode>{};
    for (var i = 0; i < 30; i++) {
      final day = state.today.subtract(Duration(days: i));
      final mode = state.fastingModeFor(day);
      if (mode != FastingMode.none) modes[day] = mode;
    }
    if (modes.isEmpty) {
      return SoftCard(
        child: Row(
          children: [
            Image.asset('assets/icons/act_sahur.png', width: 34, height: 34),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Belum ada catatan puasa. Yuk mulai hari ini!',
                style: kBodyStyle,
              ),
            ),
          ],
        ),
      );
    }
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        children: [
          for (final entry in modes.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
              child: Row(
                children: [
                  Image.asset(
                    entry.value == FastingMode.half
                        ? 'assets/icons/act_half_fast.png'
                        : 'assets/icons/act_full_fast.png',
                    width: 24,
                    height: 24,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      '${weekdayName(entry.key)}, ${formatDateId(entry.key)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      entry.value == FastingMode.half
                          ? 'Setengah hari'
                          : state.hijriFor(entry.key).shortLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kCaptionStyle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

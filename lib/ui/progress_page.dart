import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../main.dart' show AppScope;
import 'widgets.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final badges = state.badges;
    final unlocked = badges.where((b) => b.unlocked).length;

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
        children: [
          Row(
            children: [
              Image.asset('assets/icons/nav_stars.png', width: 40, height: 40),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Bintang & Lencana', style: kTitleStyle),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Kumpulkan bintang dari sholat dan puasa. Setiap 10 bintang, levelmu naik!',
            style: kBodyStyle,
          ),
          const SizedBox(height: 16),
          _LevelCard(state: state),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(Icons.calendar_month_rounded,
                  size: 18, color: AppColors.tealDark),
              SizedBox(width: 6),
              Expanded(
                child: Text('7 Hari Terakhir',
                    style: kSectionStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SoftCard(child: _WeeklyChart(state: state)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  image: 'assets/icons/nav_home.png',
                  value: '${state.totalPrayers}',
                  label: 'sholat dicatat',
                  color: AppColors.mint,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  image: 'assets/icons/badge_week.png',
                  value: '${state.completeStreak}',
                  label: 'hari lengkap',
                  color: AppColors.amberSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  image: 'assets/icons/badge_fasting.png',
                  value: '${state.totalFastingDays}',
                  label: 'puasa penuh',
                  color: AppColors.skySoft,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  image: 'assets/icons/badge_gold.png',
                  value: '$unlocked/${badges.length}',
                  label: 'lencana',
                  color: AppColors.lilacSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Lencana ($unlocked/${badges.length})',
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              for (final badge in badges) _BadgeTile(badge: badge),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            color: AppColors.skySoft,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/icons/nav_stars.png',
                    width: 34, height: 34),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Bintang didapat dari: 1 bintang per sholat, bonus 2 bila '
                    'lengkap 5 waktu, dan 3 bintang bila puasa penuh.',
                    style: TextStyle(
                        fontSize: 12.5, height: 1.5, color: AppColors.inkSoft),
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

class _LevelCard extends StatelessWidget {
  final AppState state;

  const _LevelCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final stars = state.totalStars;
    final intoLevel = stars % 10;
    return SoftCard(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE9A8), Color(0xFFFFC94A)],
      ),
      borderColor: const Color(0xFFFFD978),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset('assets/icons/badge_gold.png', width: 54, height: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.levelTitle,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Level ${state.level} · $stars bintang',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.amberDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          KidProgress(value: intoLevel / 10),
          const SizedBox(height: 8),
          Text(
            'Kurang ${10 - intoLevel} bintang lagi untuk Level ${state.level + 1}! 🎉',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF6E5106),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final AppState state;

  const _WeeklyChart({required this.state});

  @override
  Widget build(BuildContext context) {
    final days = <DateTime>[];
    for (var i = 6; i >= 0; i--) {
      days.add(state.today.subtract(Duration(days: i)));
    }
    const maxStars = 10.0;
    const barColors = [
      AppColors.teal,
      AppColors.amber,
      AppColors.sky,
      AppColors.rose,
      AppColors.lilac,
      AppColors.peach,
      Color(0xFF7BD3C3),
    ];
    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${state.starsFor(days[i])}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                        begin: 0,
                        end: (state.starsFor(days[i]) / maxStars)),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      height: 10 + 84 * value,
                      decoration: BoxDecoration(
                        color: state.starsFor(days[i]) > 0
                            ? barColors[i]
                            : AppColors.locked,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i == 6
                        ? 'Ini'
                        : ['S', 'S', 'R', 'K', 'J', 'S', 'M'][days[i].weekday - 1],
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.inkSoft,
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

class _StatTile extends StatelessWidget {
  final String image;
  final String value;
  final String label;
  final Color color;

  const _StatTile({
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
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Image.asset(image, width: 34, height: 34),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900),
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
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final KidBadge badge;

  const _BadgeTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.unlocked;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: unlocked ? Colors.white : const Color(0xFFF2F7F4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: unlocked ? AppColors.amber : AppColors.locked,
          width: 1.6,
        ),
      ),
      child: Row(
        children: [
          Opacity(
            opacity: unlocked ? 1 : 0.45,
            child: Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: unlocked ? AppColors.amberSoft : AppColors.locked,
                shape: BoxShape.circle,
              ),
              child: unlocked
                  ? Image.asset(badge.image)
                  : const Icon(Icons.lock_rounded,
                      size: 24, color: AppColors.inkSoft),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: unlocked ? AppColors.ink : AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10,
                      height: 1.25,
                      color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

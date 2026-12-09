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
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          const Text('Bintang & Lencana', style: kTitleStyle),
          const SizedBox(height: 6),
          const Text(
            'Kumpulkan bintang dari sholat dan puasa. Setiap 10 bintang, '
            'levelmu naik!',
            style: kBodyStyle,
          ),
          const SizedBox(height: 16),
          _LevelCard(state: state),
          const SizedBox(height: 18),
          const SectionHeader(title: '7 hari terakhir'),
          SoftCard(child: _WeeklyChart(state: state)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.mosque_rounded,
                  value: '${state.totalPrayers}',
                  label: 'sholat dicatat',
                  color: AppColors.mint,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  value: '${state.completeStreak}',
                  label: 'hari lengkap',
                  color: AppColors.amberSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.nights_stay_rounded,
                  value: '${state.totalFastingDays}',
                  label: 'hari puasa',
                  color: AppColors.skySoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.military_tech_rounded,
                  value: '$unlocked/${badges.length}',
                  label: 'lencana',
                  color: AppColors.roseSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Lencana ($unlocked/${badges.length})'),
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
          const SizedBox(height: 16),
          const SoftCard(
            color: AppColors.skySoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: Color(0xFF4A5A6A)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Bintang didapat dari: 1 bintang per sholat, bonus 2 bila '
                    'lengkap 5 waktu, dan 3 bintang bila puasa penuh.',
                    style: TextStyle(
                        fontSize: 12.5, height: 1.45, color: AppColors.inkSoft),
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.amber, Color(0xFFE07C1F)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.amber.withOpacity(0.35),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(state.levelEmoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.levelTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF3F2800),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Level ${state.level} · $stars bintang',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5C3D07),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: intoLevel / 10,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.4),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF3F2800)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kurang ${10 - intoLevel} bintang lagi untuk level ${state.level + 1}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5C3D07),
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
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${state.starsFor(day)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: state.starsFor(day) > 0
                          ? AppColors.tealDark
                          : AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                        begin: 0, end: (state.starsFor(day) / maxStars)),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8 + 86 * value,
                      decoration: BoxDecoration(
                        color: state.starsFor(day) > 0
                            ? AppColors.teal
                            : AppColors.locked,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    day == state.today
                        ? 'Ini'
                        : ['S', 'S', 'R', 'K', 'J', 'S', 'M'][day.weekday - 1],
                    style: kCaptionStyle,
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
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: color,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.tealDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
                Text(label, style: kCaptionStyle),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? Colors.white : const Color(0xFFF1F5F7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: unlocked ? AppColors.amber : AppColors.locked,
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: unlocked ? AppColors.amberSoft : AppColors.locked,
              shape: BoxShape.circle,
            ),
            child: Icon(
              unlocked ? badge.icon : Icons.lock_rounded,
              size: 22,
              color: unlocked ? const Color(0xFF8A5A00) : AppColors.inkSoft,
            ),
          ),
          const SizedBox(width: 10),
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
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: unlocked ? AppColors.ink : AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10.5,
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

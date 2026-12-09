import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/fasting.dart';
import '../core/hijri_date.dart';
import '../core/theme.dart';
import '../data/app_state.dart';
import '../main.dart' show AppScope;
import 'widgets.dart';

class FastingPage extends StatefulWidget {
  const FastingPage({super.key});

  @override
  State<FastingPage> createState() => _FastingPageState();
}

class _FastingPageState extends State<FastingPage> {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.today;
    final hijri = state.todayHijri;
    final info = fastingInfoFor(today, hijri);
    final done = state.isFasting(today);
    final suggestions = fastingSuggestions(
      today,
      days: 21,
      hijriOffset: state.data.hijriOffset,
    );

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(child: Text('Puasa', style: kTitleStyle)),
              Pill(label: hijri.shortLabel, icon: Icons.nights_stay_rounded),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2B3A67), Color(0xFF4C3C7A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2B3A67).withOpacity(0.3),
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
                    IconBadge(
                      icon: _fastingIcon(info.kind),
                      color: Colors.white,
                      background: Colors.white.withOpacity(0.16),
                      size: 44,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        info.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  info.subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        done
                            ? 'Alhamdulillah, puasamu tercatat!'
                            : 'Sudah berniat puasa hari ini?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            done ? Colors.white : AppColors.amber,
                        foregroundColor: done
                            ? const Color(0xFF2B3A67)
                            : const Color(0xFF4A3000),
                        minimumSize: const Size(0, 44),
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        state.toggleFasting(today);
                      },
                      child: Text(done ? 'Batalkan' : 'Aku Puasa'),
                    ),
                  ],
                ),
                if (hijri.isRamadan) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (hijri.day / 30).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.18),
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.amber),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ramadan hari ke-${hijri.day} · total puasa Ramadan kamu '
                    '${state.totalFastingDays} hari',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          _StatsRow(state: state),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Puasa sunnah terdekat'),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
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
          const SectionHeader(title: 'Kenali puasa kita'),
          const _InfoCard(
            icon: Icons.nights_stay_rounded,
            title: 'Puasa Ramadan',
            body:
                'Wajib bagi yang sudah baligh dan mampu. Dari terbit fajar '
                'sampai terbenam matahari.',
            color: AppColors.skySoft,
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            icon: Icons.wb_sunny_rounded,
            title: 'Puasa Senin & Kamis',
            body:
                'Sunnah yang rutin dilakukan Nabi ﷺ. Boleh dipilih salah satu '
                'atau keduanya.',
            color: AppColors.mint,
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            icon: Icons.brightness_6_rounded,
            title: 'Puasa Ayyamul Bidh',
            body:
                'Puasa pada tanggal 13, 14, dan 15 setiap bulan hijriah, '
                'kecuali hari yang dilarang berpuasa.',
            color: AppColors.amberSoft,
          ),
          const SizedBox(height: 14),
          const SoftCard(
            color: Color(0xFFFFF6E5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.volunteer_activism_rounded, color: AppColors.tealDark),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Anak yang belum baligh boleh berlatih puasa setengah hari. '
                    'Kalau sakit atau sedang haid, puasa bisa ditinggalkan dulu.',
                    style: TextStyle(
                        fontSize: 12.5, height: 1.45, color: AppColors.inkSoft),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Riwayat puasa'),
          _FastingHistory(state: state),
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

class _StatsRow extends StatelessWidget {
  final AppState state;

  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            icon: Icons.nights_stay_rounded,
            value: '${state.totalFastingDays}',
            label: 'hari puasa',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            icon: Icons.local_fire_department_rounded,
            value: '${state.fastingStreak}',
            label: 'streak puasa',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            icon: Icons.star_rounded,
            value: '${state.totalStars}',
            label: 'bintang',
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.tealDark),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(label, style: kCaptionStyle, textAlign: TextAlign.center),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _fastingIcon(suggestion.info.kind),
              size: 20,
              color: AppColors.tealDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weekdayName(date)}, ${formatDateShortId(date)}',
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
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
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft),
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
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.tealDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(body,
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.inkSoft)),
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
    final days = <DateTime>[];
    for (var i = 0; i < 14; i++) {
      days.add(state.today.subtract(Duration(days: i)));
    }
    final active = days.where((d) => state.isFasting(d)).toList();
    if (active.isEmpty) {
      const SoftCard(
        child: Row(
          children: [
            Icon(Icons.eco_rounded, color: AppColors.teal, size: 24),
            SizedBox(width: 10),
            Expanded(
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: [
          for (final day in active)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.teal, size: 19),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${weekdayName(day)}, ${formatDateId(day)}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      state.hijriFor(day).shortLabel,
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

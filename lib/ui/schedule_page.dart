import 'package:flutter/material.dart';

import '../core/hijri_date.dart';
import '../core/prayer_times.dart';
import '../core/theme.dart';
import '../data/app_state.dart';
import '../main.dart' show AppScope;
import 'city_picker.dart';
import 'widgets.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _offset = 0; // hari relatif terhadap hari ini

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = state.today;
    final date = today.add(Duration(days: _offset));
    final times = state.timesFor(date);
    final hijri = state.hijriFor(date);
    final next = _offset == 0 ? _nextKey(times) : null;

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Jadwal Sholat', style: kTitleStyle),
              ),
              Pill(
                label: state.city.timezoneLabel,
                icon: Icons.public_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () async {
              final picked =
                  await showCityPicker(context, selectedId: state.city.id);
              if (picked != null) {
                await state.saveProfile(
                  name: state.data.name,
                  cityId: picked.id,
                  methodId: state.data.methodId,
                  hijriOffset: state.data.hijriOffset,
                );
              }
            },
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.location_on_rounded,
                  color: AppColors.teal,
                  size: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.city.name}, ${state.city.province}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.method.label} · ${state.method.hint}',
                        style: kCaptionStyle,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined,
                    size: 18, color: AppColors.inkSoft),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final dayOffset = index - 2;
                final day = today.add(Duration(days: dayOffset));
                final selected = dayOffset == _offset;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _offset = dayOffset),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.teal : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color:
                              selected ? AppColors.teal : AppColors.locked,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayOffset == 0
                                ? 'Hari ini'
                                : weekdayName(day).substring(0, 3),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color:
                                  selected ? Colors.white70 : AppColors.inkSoft,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: selected ? Colors.white : AppColors.ink,
                            ),
                          ),
                          Text(
                            monthNames[day.month - 1].substring(0, 3),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color:
                                  selected ? Colors.white70 : AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  _offset == 0 ? 'Hari ini' : weekdayName(date),
                  style: kSectionStyle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  hijri.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kCaptionStyle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Column(
              children: [
                for (final key in PrayerTimes.order)
                  if (times[key] != null)
                    _TimeRow(
                      labelKey: key,
                      label: PrayerTimes.labels[key] ?? key,
                      time: times[key]!,
                      highlight: next == key,
                      dim: key == 'imsak' || key == 'sunrise',
                    ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SoftCard(
            color: AppColors.skySoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: Color(0xFF6B7A8C)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Waktu sholat dihitung dari koordinat kota. Selisih 1-2 menit '
                    'dengan jadwal masjid bisa terjadi. Imsak dan Terbit bukan '
                    'waktu sholat, hanya penanda.',
                    style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppColors.inkSoft),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_offset == 0)
            _TodayChecklist(today: today, state: state),
        ],
      ),
    );
  }

  String? _nextKey(Map<String, DateTime> times) {
    final now = DateTime.now();
    for (final key in ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      final time = times[key];
      if (time != null && time.isAfter(now)) return key;
    }
    return null;
  }
}

class _TimeRow extends StatelessWidget {
  final String labelKey;
  final String label;
  final DateTime time;
  final bool highlight;
  final bool dim;

  const _TimeRow({
    required this.labelKey,
    required this.label,
    required this.time,
    this.highlight = false,
    this.dim = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.mint : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          PrayerIcon(prayerKey: labelKey, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          highlight ? FontWeight.w800 : FontWeight.w600,
                      color: dim ? AppColors.inkSoft : AppColors.ink,
                    ),
                  ),
                ),
                if (highlight) ...[
                  const SizedBox(width: 8),
                  const Pill(label: 'Berikutnya', background: AppColors.teal, foreground: Colors.white),
                ],
              ],
            ),
          ),
          Text(
            formatClock(time),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: dim ? AppColors.inkSoft : AppColors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayChecklist extends StatelessWidget {
  final DateTime today;
  final AppState state;

  const _TodayChecklist({required this.today, required this.state});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Centang sholatmu', style: kSectionStyle),
          const SizedBox(height: 4),
          const Text('Ketuk untuk menandai sudah sholat.',
              style: kCaptionStyle),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final key in kPrayerKeys)
                _Chip(
                  label: kPrayerShort[key] ?? key,
                  icon: kPrayerIcons[key] ?? Icons.mosque_rounded,
                  done: state.isPrayerDone(key, today),
                  onTap: () => state.togglePrayer(key, today),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool done;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.icon,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: done ? AppColors.teal : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: done ? AppColors.teal : AppColors.locked,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: done ? Colors.white : AppColors.tealDark,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: done ? Colors.white : AppColors.ink,
              ),
            ),
            if (done) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}

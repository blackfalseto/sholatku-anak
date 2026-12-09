import 'package:flutter/material.dart';

import '../core/prayer_times.dart';
import '../core/theme.dart';

const Map<String, String> kPrayerEmoji = {
  'imsak': '🌙',
  'fajr': '🌄',
  'sunrise': '🌤️',
  'dhuhr': '☀️',
  'asr': '🌇',
  'maghrib': '🌆',
  'isha': '🌌',
};

const Map<String, String> kPrayerShort = {
  'fajr': 'Subuh',
  'dhuhr': 'Dzuhur',
  'asr': 'Ashar',
  'maghrib': 'Maghrib',
  'isha': 'Isya',
};

const List<String> kPrayerKeys = kObligatoryPrayers;

/// Latar bergradasi lembut, dipakai di semua halaman.
class AppBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final bool dark;

  const AppBackground({
    super.key,
    required this.child,
    this.colors,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = colors ?? gradientForHour(DateTime.now().hour);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: DefaultTextStyle(
          style: TextStyle(
            color: dark ? Colors.white : AppColors.ink,
            fontFamily: null,
          ),
          child: child,
        ),
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final double elevation;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
    this.radius = 24,
    this.onTap,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor == null ? null : Border.all(color: borderColor!),
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDark.withOpacity(0.06 + 0.02 * elevation),
            blurRadius: 18 + 6 * elevation,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: kSectionStyle)),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.tealDark,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: Text(action!,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;

  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.background = AppColors.mint,
    this.foreground = AppColors.tealDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikon vektor per waktu sholat (pengganti emoji agar tampil konsisten).
const Map<String, IconData> kPrayerIcons = {
  'imsak': Icons.dark_mode_outlined,
  'fajr': Icons.wb_twilight_rounded,
  'sunrise': Icons.flare_rounded,
  'dhuhr': Icons.wb_sunny_rounded,
  'asr': Icons.brightness_6_rounded,
  'maghrib': Icons.nights_stay_rounded,
  'isha': Icons.auto_awesome_rounded,
};

const Map<String, Color> kPrayerColors = {
  'imsak': Color(0xFF64748B),
  'fajr': Color(0xFF6366F1),
  'sunrise': Color(0xFFD97706),
  'dhuhr': Color(0xFFEA580C),
  'asr': Color(0xFFC2410C),
  'maghrib': Color(0xFFDB2777),
  'isha': Color(0xFF4338CA),
};

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final Color? background;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? color.withOpacity(0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.52, color: color),
    );
  }
}

class PrayerIcon extends StatelessWidget {
  final String prayerKey;
  final double size;

  const PrayerIcon({super.key, required this.prayerKey, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return IconBadge(
      icon: kPrayerIcons[prayerKey] ?? Icons.mosque_rounded,
      color: kPrayerColors[prayerKey] ?? AppColors.teal,
      size: size,
    );
  }
}

/// Maskot kecil dengan gelembung ucapan.
class MascotBubble extends StatelessWidget {
  final String message;
  final bool compact;
  final Color? background;

  const MascotBubble({
    super.key,
    required this.message,
    this.compact = false,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.9, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            width: compact ? 48 : 58,
            height: compact ? 48 : 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.tealDark.withOpacity(0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.pets_rounded,
              size: compact ? 24 : 30,
              color: AppColors.teal,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: background ?? Colors.white.withOpacity(0.92),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Animasi bintang muncul lalu memudar (umpan balik saat mencentang).
class StarBurst extends StatefulWidget {
  final String emoji;
  final VoidCallback? onDone;

  const StarBurst({super.key, this.emoji = '⭐', this.onDone});

  @override
  State<StarBurst> createState() => _StarBurstState();
}

class _StarBurstState extends State<StarBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _controller.forward().whenComplete(() {
      if (mounted) widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final scale = 0.6 + 0.9 * Curves.easeOutBack.transform(t);
          final dy = -70 * Curves.easeOut.transform(t);
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: (1 - t).clamp(0.0, 1.0),
                child: Icon(
                  Icons.star_rounded,
                  color: AppColors.amber,
                  size: 38,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 46)),
            const SizedBox(height: 12),
            Text(title, style: kSectionStyle, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(subtitle, style: kBodyStyle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

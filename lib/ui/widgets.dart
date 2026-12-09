import 'package:flutter/material.dart';

import '../core/prayer_times.dart';
import '../core/theme.dart';

const Map<String, String> kPrayerIcon = {
  'imsak': 'assets/icons/prayer_imsak.png',
  'fajr': 'assets/icons/prayer_fajr.png',
  'sunrise': 'assets/icons/prayer_sunrise.png',
  'dhuhr': 'assets/icons/prayer_dhuhr.png',
  'asr': 'assets/icons/prayer_asr.png',
  'maghrib': 'assets/icons/prayer_maghrib.png',
  'isha': 'assets/icons/prayer_isha.png',
};

const Map<String, Color> kPrayerTileColor = {
  'imsak': Color(0xFFDCE9FB),
  'fajr': Color(0xFFFFF0D2),
  'sunrise': Color(0xFFFFE6CC),
  'dhuhr': Color(0xFFE6F4FF),
  'asr': Color(0xFFFFF0D2),
  'maghrib': Color(0xFFFFE4E0),
  'isha': Color(0xFFE3E6FB),
};

const Map<String, String> kPrayerShort = {
  'fajr': 'Subuh',
  'dhuhr': 'Dzuhur',
  'asr': 'Ashar',
  'maghrib': 'Maghrib',
  'isha': 'Isya',
};

const List<String> kPrayerKeys = [
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha',
];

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
  final Gradient? gradient;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
    this.radius = 26,
    this.onTap,
    this.elevation = 0,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? AppColors.border,
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDark.withOpacity(0.05 + 0.015 * elevation),
            blurRadius: 14 + 5 * elevation,
            offset: const Offset(0, 5),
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
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: kSectionStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.tealDark,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: Text(
                action!,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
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
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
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
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tile ikon bergaya stiker: kotak membulat berwarna pastel berisi ilustrasi.
class IconTile extends StatelessWidget {
  final String asset;
  final double size;
  final Color background;
  final bool selected;
  final double opacity;
  final VoidCallback? onTap;

  const IconTile({
    super.key,
    required this.asset,
    this.size = 60,
    this.background = AppColors.mint,
    this.selected = false,
    this.opacity = 1,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(size * 0.3),
            border: Border.all(
              color: selected ? AppColors.teal : Colors.white,
              width: selected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.tealDark.withOpacity(selected ? 0.18 : 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(size * 0.12),
          child: Image.asset(asset, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

/// Bar progres gemuk dengan ujung membulat.
class KidProgress extends StatelessWidget {
  final double value;
  final Color color;
  final Color track;
  final double height;

  const KidProgress({
    super.key,
    required this.value,
    this.color = AppColors.amber,
    this.track = const Color(0xFFF2E4BC),
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: track),
          FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Maskot bintang tersenyum dari aset.
class KidMascot extends StatelessWidget {
  final double size;

  const KidMascot({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.amber.withOpacity(0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: Image.asset(
        'assets/icons/nav_stars.png',
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Maskot bintang dengan gelembung ucapan.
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
          child: KidMascot(size: compact ? 48 : 58),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: background ?? Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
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
  final VoidCallback? onDone;

  const StarBurst({super.key, this.onDone});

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
                child: Image.asset(
                  'assets/icons/nav_stars.png',
                  width: 44,
                  height: 44,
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

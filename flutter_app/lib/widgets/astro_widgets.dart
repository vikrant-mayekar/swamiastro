import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/data/seed_data.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';

void showAppToast(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: isError ? AppColors.error : AppColors.primaryText,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 2),
    ),
  );
}

class SwamiAstroLogo extends StatelessWidget {
  final double size;
  const SwamiAstroLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: palette.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/swami_astro_logo.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class KundliChartWidget extends StatelessWidget {
  final List<ChartHouse> houses;
  final String title;
  final double size;

  const KundliChartWidget({
    super.key,
    required this.houses,
    required this.title,
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _KundliPainter(houses, title, palette),
      ),
    );
  }
}

class _KundliPainter extends CustomPainter {
  final List<ChartHouse> houses;
  final String title;
  final ThemePalette palette;

  _KundliPainter(this.houses, this.title, this.palette);

  static const _coords = <int, List<double>>{
    1: [0.50, 0.32, 0.50, 0.22],
    2: [0.26, 0.16, 0.25, 0.09],
    3: [0.15, 0.27, 0.09, 0.25],
    4: [0.33, 0.51, 0.23, 0.51],
    5: [0.15, 0.74, 0.09, 0.77],
    6: [0.26, 0.86, 0.25, 0.93],
    7: [0.50, 0.70, 0.50, 0.80],
    8: [0.74, 0.86, 0.75, 0.93],
    9: [0.85, 0.74, 0.90, 0.77],
    10: [0.67, 0.51, 0.77, 0.51],
    11: [0.85, 0.27, 0.90, 0.25],
    12: [0.74, 0.16, 0.75, 0.09],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pad = 6.0;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pad, pad, w - pad * 2, h - pad * 2),
      const Radius.circular(10),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFFFFFDF9));

    final diamond = Path()
      ..moveTo(w / 2, pad)
      ..lineTo(w - pad, h / 2)
      ..lineTo(w / 2, h - pad)
      ..lineTo(pad, h / 2)
      ..close();

    canvas.drawPath(diamond, Paint()..color = palette.light.withValues(alpha: 0.5));

    final borderPaint = Paint()
      ..color = palette.deep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rect, borderPaint);

    final linePaint = Paint()
      ..color = palette.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(diamond, linePaint);
    canvas.drawLine(Offset(pad, pad), Offset(w - pad, h - pad), linePaint);
    canvas.drawLine(Offset(w - pad, pad), Offset(pad, h - pad), linePaint);

    _drawText(canvas, title, Offset(w / 2, h / 2), 10.5, AppColors.mutedText, FontWeight.w700);

    for (final item in houses) {
      final pos = _coords[item.house];
      if (pos == null) continue;
      _drawText(
        canvas,
        '${item.signNumber}',
        Offset(w * pos[0], h * pos[1]),
        11,
        palette.deep,
        FontWeight.w700,
      );
      if (item.planets.isNotEmpty) {
        _drawText(
          canvas,
          item.planets.join(' '),
          Offset(w * pos[2], h * pos[3]),
          11,
          AppColors.primaryText,
          FontWeight.w700,
        );
      }
    }
  }

  void _drawText(Canvas canvas, String text, Offset center, double fontSize, Color color, FontWeight weight) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _KundliPainter oldDelegate) => true;
}

class AstrologerAvatar extends StatelessWidget {
  final Map<String, dynamic> config;
  final double size;
  final bool online;

  const AstrologerAvatar({
    super.key,
    required this.config,
    this.size = 56,
    this.online = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgVal = (config['bg'] as num?)?.toInt() ?? 0xFFFFF3E0;
    final robeVal = (config['robe'] as num?)?.toInt() ?? 0xFFE65100;
    final isFemale = config['female'] == true || config['isFemale'] == true;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Color(bgVal),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.softOrangeBorder, width: 1.8),
            ),
            child: Icon(
              isFemale ? Icons.face_3 : Icons.face,
              size: size * 0.62,
              color: Color(robeVal),
            ),
          ),
          if (online)
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C3A16).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );

    return box;
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? bg;
  final Color? fg;

  const StatusBadge({
    super.key,
    required this.label,
    this.bg,
    this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg ?? palette.light,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg ?? palette.deep,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                  ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: TextStyle(fontWeight: FontWeight.w700, color: palette.deep),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: palette.light,
            child: Icon(icon, size: 28, color: palette.primary),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorBanner({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.errorSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.error, fontWeight: FontWeight.w500),
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Fix')),
        ],
      ),
    );
  }
}

Future<void> showThemePickerDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (ctx) {
      return Consumer<AppState>(
        builder: (context, state, _) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: const Text('App Theme Colour', style: TextStyle(fontWeight: FontWeight.w700)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: state.accentColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.color_lens, color: Colors.white, size: 28),
                      const SizedBox(height: 4),
                      Text(
                        state.user.themeColor.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: SeedData.themeSwatches.map((s) {
                    final hex = s['hex'] as String;
                    final col = Color(s['value'] as int);
                    final active = state.accentColor.toARGB32() == col.toARGB32();
                    return GestureDetector(
                      onTap: () => state.setAccentColor(col, hex),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                          border: active ? Border.all(color: AppColors.primaryText, width: 3) : null,
                        ),
                        child: active ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Ok'),
              ),
            ],
          );
        },
      );
    },
  );
}

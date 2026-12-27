import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primaryOrange = Color(0xFFF05A00);
  static const Color deepOrange = Color(0xFFD94700);
  static const Color secondaryOrange = Color(0xFFFF8A00);
  static const Color lightOrange = Color(0xFFFFF0DF);
  static const Color softPeach = Color(0xFFFFE5CA);
  static const Color background = Color(0xFFFFFAF5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF242424);
  static const Color textSecondary = Color(0xFF858585);
  static const Color border = Color(0xFFEEDFD3);
  static const Color success = Color(0xFF16A36A);
  static const Color successSoft = Color(0xFFE7F7F0);
  static const Color error = Color(0xFFE53935);
  static const Color errorSoft = Color(0xFFFDECEC);
  static const Color warning = Color(0xFFE9A23B);
  static const Color warningSoft = Color(0xFFFFF5E0);
  static const Color accentGold = Color(0xFFE9A23B);
}

class AppTheme {
  AppTheme._();

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryOrange, AppColors.secondaryOrange],
  );

  static const LinearGradient deepGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.deepOrange, AppColors.primaryOrange, AppColors.secondaryOrange],
  );

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFFF05A00).withValues(alpha: 0.07),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        primary: AppColors.primaryOrange,
        secondary: AppColors.secondaryOrange,
        surface: AppColors.cardBackground,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryOrange, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}

class SwamiBrandLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool lightText;

  const SwamiBrandLogo({
    super.key,
    this.size = 42,
    this.showText = true,
    this.lightText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: lightText ? Colors.white.withValues(alpha: 0.7) : AppColors.accentGold,
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/images/swami_astro_logo.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.primaryOrange,
              child: const Icon(Icons.wb_sunny_rounded, color: Colors.white),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SWAMI ASTRO',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: lightText ? Colors.white : AppColors.textPrimary,
                ),
              ),
              Text(
                'ACHARYA PARTNER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: lightText
                      ? Colors.white.withValues(alpha: 0.88)
                      : AppColors.primaryOrange,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class AstroAvatarImage extends StatelessWidget {
  final String? avatarUrl;
  final String name;
  final double size;
  final int indexFallback;

  const AstroAvatarImage({
    super.key,
    this.avatarUrl,
    required this.name,
    this.size = 52,
    this.indexFallback = 1,
  });

  static const List<String> _localPortraits = [
    'assets/images/astrologers/astrologer_meera.jpg',
    'assets/images/astrologers/astrologer_raghav.jpg',
    'assets/images/astrologers/astrologer_dev.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final portraitPath = _localPortraits[indexFallback % _localPortraits.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lightOrange,
        border: Border.all(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null && avatarUrl!.startsWith('http')
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.asset(portraitPath, fit: BoxFit.cover),
            )
          : Image.asset(
              portraitPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'A',
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryOrange,
                  ),
                ),
              ),
            ),
    );
  }
}

class PrimaryGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;

  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.brandGradient : null,
            color: enabled ? null : AppColors.textSecondary.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(18),
            boxShadow: enabled ? AppTheme.softShadow : null,
          ),
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: Colors.white, size: 19),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

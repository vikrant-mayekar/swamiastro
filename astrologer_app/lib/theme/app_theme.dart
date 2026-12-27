import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primaryOrange = Color(0xFFF05A00);
  static const Color deepOrange = Color(0xFFD94700);
  static const Color secondaryOrange = Color(0xFFFF8A00);
  static const Color lightOrange = Color(0xFFFFF0DF);
  static const Color onboardingLightOrange = Color(0xFFFFEEDD);
  static const Color onboardingOrange = Color(0xFFF45B00);
  static const Color onboardingGold = Color(0xFFE9A23B);
  static const Color onboardingText = Color(0xFF351B12);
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
    colors: [Color(0xFFF66B14), AppColors.primaryOrange, AppColors.deepOrange],
  );

  static const LinearGradient pillGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.onboardingOrange, AppColors.secondaryOrange],
  );

  static const LinearGradient deepGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.deepOrange, AppColors.primaryOrange, AppColors.secondaryOrange],
  );

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFFF05A00).withValues(alpha: 0.08),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: const Color(0xFF351B12).withValues(alpha: 0.04),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static List<BoxShadow> cardAmbientShadow = [
    BoxShadow(
      color: AppColors.onboardingOrange.withValues(alpha: 0.09),
      blurRadius: 28,
      spreadRadius: 1,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: const Color(0xFF351B12).withValues(alpha: 0.06),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lightText ? Colors.white.withValues(alpha: 0.18) : Colors.white,
            border: Border.all(
              color: lightText ? Colors.white.withValues(alpha: 0.55) : AppColors.accentGold,
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/images/auth/01-swami-astro-brand-logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Image.asset(
              'assets/images/swami_astro_logo.jpg',
              fit: BoxFit.cover,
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
                'Swami Astro',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  color: lightText ? Colors.white : AppColors.onboardingText,
                ),
              ),
              Text(
                'ACHARYA PARTNER',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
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
    this.indexFallback = 0,
  });

  static const List<String> _localPortraits = [
    'assets/images/astrologers/dr_meera_sharma.png',
    'assets/images/astrologers/acharya_raghav.png',
    'assets/images/astrologers/acharya_dev.png',
    'assets/images/astrologers/swami_omkaranand.png',
    'assets/images/astrologers/acharya_kavita.png',
  ];

  String _resolvePortraitAsset() {
    final lower = name.toLowerCase();
    if (lower.contains('meera')) return 'assets/images/astrologers/dr_meera_sharma.png';
    if (lower.contains('kavita')) return 'assets/images/astrologers/acharya_kavita.png';
    if (lower.contains('raghav')) return 'assets/images/astrologers/acharya_raghav.png';
    if (lower.contains('dev')) return 'assets/images/astrologers/acharya_dev.png';
    if (lower.contains('omkar')) return 'assets/images/astrologers/swami_omkaranand.png';
    return _localPortraits[indexFallback % _localPortraits.length];
  }

  @override
  Widget build(BuildContext context) {
    final portraitPath = _resolvePortraitAsset();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lightOrange,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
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

class AuthTempleFooter extends StatelessWidget {
  final double height;

  const AuthTempleFooter({super.key, this.height = 78});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.72,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Image.asset(
            'assets/images/auth/05-temple-mountain-footer.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}

class AuthenticationHeader extends StatelessWidget {
  final bool orangeHeader;
  final bool showAstrologerBadge;
  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  const AuthenticationHeader({
    super.key,
    this.orangeHeader = false,
    this.showAstrologerBadge = false,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    if (orangeHeader) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        decoration: const BoxDecoration(
          gradient: AppTheme.brandGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -54,
                top: -28,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.18,
                    child: Image.asset(
                      'assets/images/auth/02-zodiac-wheel.png',
                      width: 170,
                      height: 170,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (showAstrologerBadge)
                Positioned(
                  right: 16,
                  bottom: 12,
                  child: IgnorePointer(
                    child: Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/auth/04-astrologer-portrait.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BackCircleButton(onTap: onBack),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/images/auth/01-swami-astro-brand-logo.png',
                                width: 48,
                                height: 42,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 2),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Swami Astro • Acharya',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        trailing ?? const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: EdgeInsets.only(right: showAstrologerBadge ? 88 : 0),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.only(right: showAstrologerBadge ? 88 : 0),
                      child: Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Ivory header variant (matches Registration / Verification screens in User App)
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -62,
          top: -8,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.22,
              child: Image.asset(
                'assets/images/auth/02-zodiac-wheel.png',
                width: 176,
                height: 176,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            children: [
              Row(
                children: [
                  if (onBack != null)
                    _BackCircleButton(onTap: onBack)
                  else
                    const SizedBox(width: 40),
                  const Spacer(),
                  Image.asset(
                    'assets/images/auth/01-swami-astro-brand-logo.png',
                    width: 48,
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  trailing ?? const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Swami Astro',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4B1E0D),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 82,
                height: 2.5,
                decoration: BoxDecoration(
                  gradient: AppTheme.pillGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onboardingText,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BackCircleButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _BackCircleButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: AppTheme.softShadow,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.chevron_left_rounded, size: 24, color: AppColors.textPrimary),
        onPressed: onTap ?? () => Navigator.of(context).maybePop(),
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
  final bool pill;

  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 52,
    this.pill = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final radius = pill ? 999.0 : 18.0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.pillGradient : null,
            color: enabled ? null : AppColors.textSecondary.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(radius),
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
                    padding: const EdgeInsets.symmetric(horizontal: 14),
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

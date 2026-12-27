import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/screens/service_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';

/// Maps each astrologer deterministically to a crisp local studio portrait asset.
String astrologerStudioPortrait(Astrologer astro) {
  final isFemale = astro.avatarConfig['female'] == true ||
      astro.avatarConfig['isFemale'] == true;
  if (isFemale) {
    return 'assets/images/astrologers/dr_meera_sharma.png';
  }
  switch (astro.id % 3) {
    case 0:
      return 'assets/images/astrologers/swami_omkaranand.png';
    case 1:
      return 'assets/images/astrologers/acharya_raghav.png';
    default:
      return 'assets/images/astrologers/acharya_dev.png';
  }
}

/// Compact consultation count formatting (e.g. 17061 -> 17.1K+).
String formatConsultCount(int count) {
  if (count >= 1000) {
    final k = (count / 1000.0).toStringAsFixed(1);
    return k.endsWith('.0') ? '${k.substring(0, k.length - 2)}K+' : '${k}K+';
  }
  return '$count+';
}

/// Warm gradient + Om logo header with wallet pill, notification badge & profile shortcut.
class HomeDashboardHeader extends StatelessWidget {
  final AppState state;
  final VoidCallback onMenuTap;
  final VoidCallback onWalletTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final VoidCallback onSearchTap;

  const HomeDashboardHeader({
    super.key,
    required this.state,
    required this.onMenuTap,
    required this.onWalletTap,
    required this.onNotificationsTap,
    required this.onProfileTap,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final firstName = state.user.name.trim().isEmpty
        ? 'Seeker'
        : state.user.name.trim().split(RegExp(r'\s+')).first;
    final greeting = state.currentLangInfo['greeting'] ?? 'Namaste';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(12, topPad + 8, 16, 42),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF66B14),
                AppColors.authPrimary,
                AppColors.authDeep,
              ],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: 36,
                top: -28,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.16,
                    child: Image.asset(
                      'assets/images/auth/02-zodiac-wheel.png',
                      width: 118,
                      height: 118,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 25),
                    onPressed: onMenuTap,
                    tooltip: 'Open Menu',
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Image.asset(
                      'assets/images/auth/01-swami-astro-brand-logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Swami Astro',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        Text(
                          '$greeting, $firstName 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: onWalletTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.65), width: 1.1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            '₹${state.user.walletBalance}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
                        onPressed: onNotificationsTap,
                        tooltip: 'Notifications',
                      ),
                      if (state.unreadCount > 0)
                        Positioned(
                          right: 6,
                          top: 5,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD54F),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.authDeep, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onProfileTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFD7B0), width: 1.4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        firstName.characters.first.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.authDeep,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: -24,
          child: Material(
            color: AppColors.authWhite,
            borderRadius: BorderRadius.circular(26),
            elevation: 0,
            child: InkWell(
              onTap: onSearchTap,
              borderRadius: BorderRadius.circular(26),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.authWhite,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: const Color(0xFFF3E2D2), width: 1.1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.authPrimary.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.authSecondaryText, size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Search astrologers, Kundli, Tarot, Vastu...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.authSecondaryText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.mic_none_rounded, color: AppColors.authSecondaryText, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Interactive multi-slide promotional hero banner carousel.
class HomePromoCarousel extends StatefulWidget {
  final VoidCallback onConsultNow;
  final VoidCallback onOpenKundli;
  final VoidCallback onOpenLive;

  const HomePromoCarousel({
    super.key,
    required this.onConsultNow,
    required this.onOpenKundli,
    required this.onOpenLive,
  });

  @override
  State<HomePromoCarousel> createState() => _HomePromoCarouselState();
}

class _HomePromoCarouselState extends State<HomePromoCarousel> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      (
        title: 'Get Personal\nAstrology Guidance',
        subtitle: 'Talk to verified astrologers for\nlife, career, love and more.',
        cta: 'Consult Now',
        image: 'assets/images/onboarding/onboarding_2.png',
        onTap: widget.onConsultNow,
      ),
      (
        title: 'Free North Indian\nKundli & Gun Milan',
        subtitle: 'Generate instant Birth Chart,\nNavamsa & daily Muhurat.',
        cta: 'Check Kundli',
        image: 'assets/images/onboarding/onboarding_1.png',
        onTap: widget.onOpenKundli,
      ),
      (
        title: 'Private 1-on-1 Live\nAcharya Sessions',
        subtitle: 'Verified Vedic & Tarot experts\nstarting from ₹20/min.',
        cta: 'Join Live',
        image: 'assets/images/onboarding/onboarding_3.png',
        onTap: widget.onOpenLive,
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 158,
          child: PageView.builder(
            controller: _controller,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, idx) {
              final slide = slides[idx];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF8F0),
                        Color(0xFFFFEBCD),
                        Color(0xFFFED8AE),
                      ],
                    ),
                    border: Border.all(color: const Color(0xFFF8DCC0), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.authPrimary.withValues(alpha: 0.10),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -12,
                          top: -10,
                          bottom: -10,
                          width: 175,
                          child: ShaderMask(
                            shaderCallback: (rect) => const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Colors.transparent, Colors.white, Colors.white],
                              stops: [0.0, 0.35, 1.0],
                            ).createShader(rect),
                            blendMode: BlendMode.dstIn,
                            child: Image.asset(
                              slide.image,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 130, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slide.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.18,
                                      color: Color(0xFF8C2D00),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    slide.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      height: 1.32,
                                      color: AppColors.authText,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: slide.onTap,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    gradient: AuthTokens.orangeGradient,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.authPrimary.withValues(alpha: 0.32),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        slide.cta,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final active = _page == i;
            return GestureDetector(
              onTap: () => _controller.animateToPage(
                i,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: active ? 18 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: active ? AppColors.authPrimary : const Color(0xFFE7CFC0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Section header with leading warm orange glyph and trailing action arrow.
class HomeSectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const HomeSectionTitle({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: AppColors.authLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: AppColors.authPrimary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.authText,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.authSecondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.authPrimary,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.authPrimary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tactile white rounded service tile matching the reference quick-access row.
class QuickServiceTile extends StatelessWidget {
  final String label;
  final String? imageAsset;
  final IconData? fallbackIcon;
  final VoidCallback onTap;

  const QuickServiceTile({
    super.key,
    required this.label,
    this.imageAsset,
    this.fallbackIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.authWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF3E4D6), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8C4612).withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.authLight,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: imageAsset != null
                  ? Image.asset(imageAsset!, fit: BoxFit.cover)
                  : Icon(fallbackIcon ?? Icons.grid_view_rounded, color: AppColors.authPrimary, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                height: 1.15,
                color: AppColors.authText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live Astrologer portrait card with online badge, rating, pricing & Chat/Call buttons.
class LiveAstrologerCard extends StatelessWidget {
  final Astrologer astrologer;
  final VoidCallback onProfileTap;
  final VoidCallback onChatTap;
  final VoidCallback onCallTap;

  const LiveAstrologerCard({
    super.key,
    required this.astrologer,
    required this.onProfileTap,
    required this.onChatTap,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final portraitPath = astrologerStudioPortrait(astrologer);
    final spec = astrologer.specializations.isNotEmpty
        ? astrologer.specializations.first
        : 'Vedic Astrology';

    return Container(
      width: 164,
      decoration: BoxDecoration(
        color: AppColors.authWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E4D6), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8C4612).withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onProfileTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        portraitPath,
                        width: double.infinity,
                        height: 88,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    if (astrologer.online)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 3.2, backgroundColor: AppColors.success),
                              SizedBox(width: 4),
                              Text(
                                'Online',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  astrologer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.authText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  spec,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.authSecondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.authGold, size: 15),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        '${astrologer.rating.toStringAsFixed(1)} (${formatConsultCount(astrologer.consultationsCount)})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.authText,
                        ),
                      ),
                    ),
                    Text(
                      '₹${astrologer.pricePerMin}/m',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.authPrimary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onChatTap,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.authWhite,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE7CFC0)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble_outline_rounded, size: 12.5, color: AppColors.authText),
                              SizedBox(width: 4),
                              Text(
                                'Chat',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.authText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: onCallTap,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: AuthTokens.orangeGradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.call_rounded, size: 12.5, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'Call',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Zodiac Rashi selection card with crisp saffron emblem & selected checkmark pill.
class ZodiacSignCard extends StatelessWidget {
  final ZodiacSign sign;
  final bool selected;
  final VoidCallback onTap;

  const ZodiacSignCard({
    super.key,
    required this.sign,
    required this.selected,
    required this.onTap,
  });

  static const Map<String, String> _symbols = {
    'aries': '♈',
    'taurus': '♉',
    'gemini': '♊',
    'cancer': '♋',
    'leo': '♌',
    'virgo': '♍',
    'libra': '♎',
    'scorpio': '♏',
    'sagittarius': '♐',
    'capricorn': '♑',
    'aquarius': '♒',
    'pisces': '♓',
  };

  @override
  Widget build(BuildContext context) {
    final glyph = _symbols[sign.id] ?? '✦';
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 68,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFF4E8) : AppColors.authWhite,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: selected ? AppColors.authPrimary : const Color(0xFFF3E4D6),
                width: selected ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.authPrimary.withValues(alpha: selected ? 0.14 : 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: selected
                          ? [AppColors.authPrimary, AppColors.authGold]
                          : [const Color(0xFFFFEFE0), const Color(0xFFFFDFC0)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$glyph\uFE0E',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.authDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  sign.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: AppColors.authText,
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            Positioned(
              right: -3,
              top: -4,
              child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  color: AppColors.authPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.authWhite, width: 1.5),
                ),
                child: const Icon(Icons.check_rounded, size: 11, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

/// Interactive unified search modal for Astrologers, Kundli, Tarot, Vastu, and Services.
Future<void> showHomeSearchSheet(
  BuildContext context, {
  required VoidCallback onSwitchToAstrologers,
}) {
  final state = context.read<AppState>();
  final ctrl = TextEditingController();

  final quickTopics = [
    (label: 'Free Kundli', sub: 'North Indian chart & Dasha', icon: Icons.auto_awesome_outlined, page: const KundliScreen()),
    (label: 'Tarot Reading', sub: '3-card intuitive spread', icon: Icons.style_outlined, page: const TarotScreen()),
    (label: 'Vastu Tips', sub: 'Direction & home harmony', icon: Icons.explore_outlined, page: const VastuScreen()),
    (label: 'Daily Horoscope', sub: 'All 12 Rashi forecasts', icon: Icons.wb_sunny_outlined, page: const HoroscopeScreen()),
    (label: 'Kundli Matching', sub: '36-point Gun Milan', icon: Icons.favorite_outline, page: const KundliMatchingScreen()),
    (label: 'Numerology', sub: 'Mulank & Bhagyank reading', icon: Icons.calculate_outlined, page: const NumerologyScreen()),
    (label: 'Astromall & Pooja', sub: 'Siddh Rudraksha & rituals', icon: Icons.local_fire_department_outlined, page: const AstromallScreen()),
  ];

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.authBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final q = ctrl.text.trim().toLowerCase();
          final matchedServices = quickTopics
              .where((t) => q.isEmpty || t.label.toLowerCase().contains(q) || t.sub.toLowerCase().contains(q))
              .toList();
          final matchedAstros = state.astrologers
              .where((a) =>
                  q.isEmpty ||
                  a.name.toLowerCase().contains(q) ||
                  a.specializations.any((s) => s.toLowerCase().contains(q)))
              .take(5)
              .toList();

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 14,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SizedBox(
              height: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.authBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search astrologers, Kundli, Tarot, Vastu...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.authPrimary),
                      suffixIcon: q.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                ctrl.clear();
                                setModalState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['Vedic', 'Tarot', 'Kundli', 'Vastu'].map((tag) {
                      return ActionChip(
                        label: Text(tag, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        backgroundColor: AppColors.authLight,
                        side: const BorderSide(color: AppColors.softOrangeBorder),
                        onPressed: () {
                          ctrl.text = tag;
                          setModalState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: (matchedServices.isEmpty && matchedAstros.isEmpty)
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No matching results',
                            description: 'Try searching Vedic, Tarot, Kundli, Vastu, or browse all astrologers.',
                            actionLabel: 'Browse All Astrologers',
                            onAction: () {
                              Navigator.pop(ctx);
                              onSwitchToAstrologers();
                            },
                          )
                        : ListView(
                            children: [
                              if (matchedServices.isNotEmpty) ...[
                                const Text(
                                  'Astrology Services',
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.authSecondaryText),
                                ),
                                const SizedBox(height: 6),
                                ...matchedServices.map((s) => ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor: AppColors.authLight,
                                        child: Icon(s.icon, color: AppColors.authPrimary, size: 18),
                                      ),
                                      title: Text(s.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                      subtitle: Text(s.sub, style: const TextStyle(fontSize: 11.5)),
                                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.authPrimary),
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => s.page));
                                      },
                                    )),
                                const SizedBox(height: 10),
                              ],
                              if (matchedAstros.isNotEmpty) ...[
                                const Text(
                                  'Verified Astrologers',
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.authSecondaryText),
                                ),
                                const SizedBox(height: 6),
                                ...matchedAstros.map((a) => ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundImage: AssetImage(astrologerStudioPortrait(a)),
                                      ),
                                      title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                      subtitle: Text('${a.specializations.join(', ')} • ₹${a.pricePerMin}/min',
                                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
                                      trailing: StatusBadge(label: a.online ? 'Online' : 'Busy'),
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => AstrologerProfileScreen(astrologer: a)));
                                      },
                                    )),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(ctrl.dispose);
}

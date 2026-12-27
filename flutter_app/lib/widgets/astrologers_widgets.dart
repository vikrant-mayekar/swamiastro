import 'package:flutter/material.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/home_dashboard_widgets.dart';

String _formatReviews(int count) {
  final s = count.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final posFromRight = s.length - i;
    buf.write(s[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buf.write(',');
    }
  }
  return buf.toString();
}

/// Top gradient branding header + ivory Astrologers title & verified expert count.
class AstrologersHeader extends StatelessWidget {
  final int walletBalance;
  final int expertCount;
  final VoidCallback onBack;
  final VoidCallback onWalletTap;

  const AstrologersHeader({
    super.key,
    required this.walletBalance,
    required this.expertCount,
    required this.onBack,
    required this.onWalletTap,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(8, topPad + 6, 16, 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF66B14), AppColors.authPrimary, AppColors.authDeep],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: 34,
                top: -28,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.16,
                    child: Image.asset(
                      'assets/images/auth/02-zodiac-wheel.png',
                      width: 112,
                      height: 112,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: onBack,
                    tooltip: 'Back',
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                    ),
                    child: Image.asset(
                      'assets/images/auth/01-swami-astro-brand-logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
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
                  ),
                  InkWell(
                    onTap: onWalletTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.65), width: 1.1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            '₹$walletBalance',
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
                ],
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -28,
              top: -18,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.15,
                  child: Image.asset(
                    'assets/images/auth/02-zodiac-wheel.png',
                    width: 126,
                    height: 126,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Astrologers',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.authText,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, size: 15, color: AppColors.authPrimary),
                      const SizedBox(width: 6),
                      Text(
                        '$expertCount verified experts',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authSecondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Real-time rounded search bar with clear control & voice/topic suggestions picker.
class AstrologersSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onVoiceOrSuggest;

  const AstrologersSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onVoiceOrSuggest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.authWhite,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFEFE2D5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.authPrimary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (_, val, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.authText),
          decoration: InputDecoration(
            filled: false,
            hintText: 'Search name, Vedic, Tarot, Vastu...',
            hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.authSecondaryText),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.authText, size: 21),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (val.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.authSecondaryText),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.mic_none_rounded, size: 20, color: AppColors.authSecondaryText),
                  onPressed: onVoiceOrSuggest,
                  tooltip: 'Search Suggestions',
                ),
              ],
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable category filter chips (All, Online, Vedic, Tarot, Numerology, Vastu, Career, Relationship).
class AstrologersFilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const AstrologersFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const _filters = [
    (label: 'All', icon: Icons.check_rounded),
    (label: 'Online', icon: Icons.circle),
    (label: 'Vedic', icon: Icons.menu_book_outlined),
    (label: 'Tarot', icon: Icons.style_outlined),
    (label: 'Numerology', icon: Icons.grid_4x4_rounded),
    (label: 'Vastu', icon: Icons.explore_outlined),
    (label: 'Career', icon: Icons.work_outline_rounded),
    (label: 'Relationship', icon: Icons.favorite_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, idx) {
          final f = _filters[idx];
          final active = selected == f.label;
          final isOnlineChip = f.label == 'Online';
          return GestureDetector(
            onTap: () => onSelected(f.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: active ? AuthTokens.orangeGradient : null,
                color: active ? null : AppColors.authWhite,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: active ? Colors.transparent : const Color(0xFFE7D8C9),
                  width: 1.1,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: AppColors.authPrimary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    f.icon,
                    size: isOnlineChip ? 9 : 15,
                    color: active
                        ? Colors.white
                        : isOnlineChip
                            ? const Color(0xFF22A45A)
                            : AppColors.authPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    f.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : AppColors.authText,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 4-tab consultation mode selector (All Modes, Call, Chat, Video) with animated orange underline.
class AstrologersModeTabs extends StatelessWidget {
  final String selectedMode;
  final ValueChanged<String> onModeChanged;

  const AstrologersModeTabs({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  static const _modes = [
    (id: 'all', label: 'All Modes', icon: null),
    (id: 'call', label: 'Call', icon: Icons.call_outlined),
    (id: 'chat', label: 'Chat', icon: Icons.chat_bubble_outline_rounded),
    (id: 'video', label: 'Video', icon: Icons.videocam_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final activeIndex = _modes.indexWhere((m) => m.id == selectedMode).clamp(0, 3);
    final alignX = -1.0 + (activeIndex * (2.0 / 3.0));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: _modes.map((m) {
              final active = m.id == selectedMode;
              return Expanded(
                child: InkWell(
                  onTap: () => onModeChanged(m.id),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (m.icon != null) ...[
                            Icon(
                              m.icon,
                              size: 16,
                              color: active ? AppColors.authPrimary : AppColors.authSecondaryText,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            m.label,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                              color: active ? AppColors.authPrimary : AppColors.authSecondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(
          height: 3,
          child: Stack(
            children: [
              const Align(
                alignment: Alignment.bottomCenter,
                child: Divider(height: 1, thickness: 1, color: Color(0xFFEDE2D6)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(alignX, 1),
                  child: FractionallySizedBox(
                    widthFactor: 0.23,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: AuthTokens.orangeGradient,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Horizontal astrologer discovery card matching the 22px rounded premium card spec.
class AstrologerListingCard extends StatelessWidget {
  final Astrologer astrologer;
  final String activeMode;
  final bool isFavorite;
  final VoidCallback onProfileTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onChatTap;
  final VoidCallback onCallTap;
  final VoidCallback onVideoTap;

  const AstrologerListingCard({
    super.key,
    required this.astrologer,
    required this.activeMode,
    required this.isFavorite,
    required this.onProfileTap,
    required this.onToggleFavorite,
    required this.onChatTap,
    required this.onCallTap,
    required this.onVideoTap,
  });

  int _displayRate() {
    if (activeMode == 'video') return astrologer.videoPricePerMin;
    if (activeMode == 'call') return astrologer.callPricePerMin;
    return astrologer.pricePerMin;
  }

  @override
  Widget build(BuildContext context) {
    final portrait = astrologerStudioPortrait(astrologer);
    final specs = astrologer.specializations.take(3).join(' • ');
    final langs = astrologer.languages.take(2).join(', ');
    final rate = _displayRate();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.authWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF3E4D6)),
        boxShadow: [
          BoxShadow(
            color: AppColors.authPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onProfileTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            portrait,
                            width: 96,
                            height: 102,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 3.2,
                                  backgroundColor: astrologer.online
                                      ? const Color(0xFF22A45A)
                                      : AppColors.authSecondaryText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  astrologer.online ? 'Online' : 'Offline',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: astrologer.online
                                        ? const Color(0xFF22A45A)
                                        : AppColors.authSecondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        astrologer.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.authText,
                                        ),
                                      ),
                                    ),
                                    if (astrologer.verified) ...[
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: Color(0xFF22A45A),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: onToggleFavorite,
                                borderRadius: BorderRadius.circular(16),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 6, bottom: 2),
                                  child: Icon(
                                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                    size: 21,
                                    color: isFavorite ? AppColors.authPrimary : AppColors.authSecondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            specs,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.authSecondaryText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${astrologer.experienceYears} yrs exp • $langs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.mutedText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.authGold, size: 17),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${astrologer.rating.toStringAsFixed(1)} (${_formatReviews(astrologer.reviewsCount)} reviews)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.authText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.authLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '₹$rate/min',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.authDeep,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionPillButton(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat',
                        filled: activeMode == 'chat',
                        onTap: onChatTap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionPillButton(
                        icon: Icons.call_rounded,
                        label: 'Call',
                        filled: activeMode != 'chat' && activeMode != 'video',
                        onTap: onCallTap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionPillButton(
                        icon: Icons.videocam_outlined,
                        label: 'Video',
                        filled: activeMode == 'video',
                        onTap: onVideoTap,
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

class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          gradient: filled ? AuthTokens.orangeGradient : null,
          color: filled ? null : AppColors.authWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: filled ? Colors.transparent : const Color(0xFFE7CFC0),
            width: 1.1,
          ),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: AppColors.authPrimary.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: filled ? Colors.white : AppColors.authText),
            const SizedBox(width: 5),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: filled ? Colors.white : AppColors.authText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

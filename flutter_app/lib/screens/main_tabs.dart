import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/screens/auth_screens.dart';
import 'package:swami_astro/screens/service_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';
import 'package:swami_astro/widgets/astrologers_widgets.dart';
import 'package:swami_astro/widgets/home_dashboard_widgets.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _tabIndex = widget.initialIndex;

  void _openRoute(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final palette = state.palette;

    final pages = [
      HomeTab(onSwitchTab: (i) => setState(() => _tabIndex = i)),
      AstrologersTab(onBack: () => setState(() => _tabIndex = 0)),
      const ChatTab(),
      const ReportsTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.white,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
              color: palette.light,
              child: Row(
                children: [
                  const SwamiAstroLogo(size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.user.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text(state.user.phone, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        Text('Wallet: ₹${state.user.walletBalance}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: palette.deep)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerTile(Icons.home_outlined, 'Home', () { Navigator.pop(context); setState(() => _tabIndex = 0); }),
                  _drawerTile(Icons.local_fire_department_outlined, 'Book a Pooja', () { Navigator.pop(context); _openRoute(const AstromallScreen(initialCategory: 'Pooja')); }),
                  _drawerTile(Icons.videocam_outlined, 'Live Sessions', () { Navigator.pop(context); _openRoute(const LiveSessionsScreen()); }),
                  _drawerTile(Icons.receipt_long_outlined, 'Order History', () { Navigator.pop(context); _openRoute(const OrderHistoryScreen()); }),
                  _drawerTile(Icons.account_balance_wallet_outlined, 'Add Money to Wallet', () { Navigator.pop(context); _openRoute(const WalletScreen()); }),
                  _drawerTile(Icons.workspace_premium_outlined, 'Buy Membership', () { Navigator.pop(context); _openRoute(const MembershipScreen()); }),
                  _drawerTile(Icons.shopping_bag_outlined, 'Astromall Store', () { Navigator.pop(context); _openRoute(const AstromallScreen()); }),
                  _drawerTile(Icons.article_outlined, 'Astrology Blog', () { Navigator.pop(context); _openRoute(const BlogListScreen()); }),
                  _drawerTile(Icons.wb_sunny_outlined, 'Daily Horoscope', () { Navigator.pop(context); _openRoute(const HoroscopeScreen()); }),
                  _drawerTile(Icons.auto_awesome_outlined, 'Free Kundli', () { Navigator.pop(context); _openRoute(const KundliScreen()); }),
                  _drawerTile(Icons.favorite_border, 'Kundli Matching', () { Navigator.pop(context); _openRoute(const KundliMatchingScreen()); }),
                  _drawerTile(Icons.color_lens_outlined, 'Theme Colour', () { Navigator.pop(context); showThemePickerDialog(context); }),
                  _drawerTile(Icons.language_outlined, 'Language Settings', () { Navigator.pop(context); _openRoute(const LanguageScreen()); }),
                  _drawerTile(Icons.star_outline, 'Reviews', () { Navigator.pop(context); _openRoute(const ReviewsScreen()); }),
                  _drawerTile(Icons.help_outline, 'FAQ & Help', () { Navigator.pop(context); _openRoute(const HelpSupportScreen()); }),
                  _drawerTile(Icons.logout, 'Logout', () async {
                    final nav = Navigator.of(context);
                    nav.pop();
                    await state.logout();
                    nav.pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false,
                    );
                  }, isDanger: true),
                ],
              ),
            ),
          ],
        ),
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.authWhite,
          border: Border(top: BorderSide(color: Color(0xFFF1E4D8), width: 1)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.authPrimary : AppColors.authSecondaryText,
              );
            }),
          ),
          child: NavigationBar(
            height: 66,
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            backgroundColor: AppColors.authWhite,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppColors.authLight,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: AppColors.authSecondaryText),
                selectedIcon: Icon(Icons.home_rounded, color: AppColors.authPrimary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline_rounded, color: AppColors.authSecondaryText),
                selectedIcon: Icon(Icons.people_rounded, color: AppColors.authPrimary),
                label: 'Astrologers',
              ),
              NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.authSecondaryText),
                selectedIcon: Icon(Icons.chat_bubble_rounded, color: AppColors.authPrimary),
                label: 'Chat',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined, color: AppColors.authSecondaryText),
                selectedIcon: Icon(Icons.explore_rounded, color: AppColors.authPrimary),
                label: 'Reports',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded, color: AppColors.authSecondaryText),
                selectedIcon: Icon(Icons.person_rounded, color: AppColors.authPrimary),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, VoidCallback onTap, {bool isDanger = false}) {
    final palette = context.read<AppState>().palette;
    return ListTile(
      leading: Icon(icon, color: isDanger ? AppColors.error : palette.deep),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDanger ? AppColors.error : AppColors.primaryText)),
      onTap: onTap,
    );
  }
}

class HomeTab extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;
  const HomeTab({super.key, required this.onSwitchTab});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  void _showMoreServicesSheet(BuildContext context) {
    final items = [
      (title: 'Kundli Matching', sub: '36-point Gun Milan', icon: Icons.favorite_outline_rounded, asset: 'assets/images/categories/kundli_matching.jpg', onTap: () => _open(context, const KundliMatchingScreen())),
      (title: 'Tarot Reading', sub: '3-card cosmic spread', icon: Icons.style_outlined, asset: 'assets/images/categories/tarot_reading.jpg', onTap: () => _open(context, const TarotScreen())),
      (title: 'Numerology', sub: 'Mulank & lucky numbers', icon: Icons.calculate_outlined, asset: 'assets/images/categories/numerology.jpg', onTap: () => _open(context, const NumerologyScreen())),
      (title: 'Ask a Question', sub: 'Written Acharya answer', icon: Icons.question_answer_outlined, asset: 'assets/images/categories/astrology_blog.jpg', onTap: () => _open(context, const AskQuestionScreen())),
      (title: 'Book Appointment', sub: '1-on-1 scheduled call', icon: Icons.calendar_month_outlined, asset: 'assets/images/categories/free_kundli.jpg', onTap: () => onSwitchTab(1)),
      (title: 'Reports Hub', sub: 'Kundli, Tarot & Vastu', icon: Icons.explore_outlined, asset: 'assets/images/categories/vastu.jpg', onTap: () => onSwitchTab(3)),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.authBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.authBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'All Astrology Services',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.authText),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.35,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final s = items[i];
                return InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    s.onTap();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.authWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF3E4D6)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(s.asset, width: 38, height: 38, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.authText)),
                              Text(s.sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: AppColors.authSecondaryText)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPanchangDetails(BuildContext context, Map<String, dynamic> p) {
    final rows = [
      ('Date', p['date_label']?.toString() ?? 'Today'),
      ('Vikram Samvat', p['vikram_samvat']?.toString() ?? 'Vikram Samvat 2083'),
      ('Tithi', p['tithi']?.toString() ?? ''),
      ('Nakshatra', p['nakshatra']?.toString() ?? ''),
      ('Yoga', p['yoga']?.toString() ?? 'Variyan Yoga'),
      ('Abhijit Muhurat', p['abhijit_muhurat']?.toString() ?? ''),
      ('Rahu Kaal', p['rahu_kaal']?.toString() ?? ''),
      ('Sunrise / Sunset', '${p['sunrise'] ?? '07:11 AM'} • ${p['sunset'] ?? '05:32 PM'}'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.authBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.authBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text("Today's Full Panchang", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.authText)),
            const SizedBox(height: 10),
            ...rows.map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(r.$1, style: const TextStyle(fontSize: 12.5, color: AppColors.authSecondaryText, fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      child: Text(r.$2, style: const TextStyle(fontSize: 13, color: AppColors.authText, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activeSign = state.horoscopes.firstWhere(
      (z) => z.id == state.selectedSignId,
      orElse: () => state.horoscopes[4],
    );

    final liveAstrologers = state.astrologers.where((a) => a.online).take(6).toList();
    final displayLive = liveAstrologers.isNotEmpty ? liveAstrologers : state.astrologers.take(5).toList();

    final featuredAstrologers = state.astrologers.where((a) => a.isCelebrity).take(6).toList();
    final displayFeatured = featuredAstrologers.isNotEmpty ? featuredAstrologers : state.astrologers.take(5).toList();

    return ColoredBox(
      color: AppColors.authBackground,
      child: RefreshIndicator(
        color: AppColors.authPrimary,
        onRefresh: () => state.syncFromBackend(),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            HomeDashboardHeader(
              state: state,
              onMenuTap: () => Scaffold.of(context).openDrawer(),
              onWalletTap: () => _open(context, const WalletScreen()),
              onNotificationsTap: () => _open(context, const NotificationsScreen()),
              onProfileTap: () => onSwitchTab(4),
              onSearchTap: () => showHomeSearchSheet(
                context,
                onSwitchToAstrologers: () => onSwitchTab(1),
              ),
            ),
            const SizedBox(height: 36),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomePromoCarousel(
                    onConsultNow: () => onSwitchTab(1),
                    onOpenKundli: () => _open(context, const KundliScreen()),
                    onOpenLive: () => _open(context, const LiveSessionsScreen()),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 96,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        QuickServiceTile(
                          label: 'Daily\nHoroscope',
                          imageAsset: 'assets/images/categories/daily_horoscope.jpg',
                          onTap: () => _open(context, const HoroscopeScreen()),
                        ),
                        const SizedBox(width: 8),
                        QuickServiceTile(
                          label: 'Free\nKundli',
                          imageAsset: 'assets/images/categories/free_kundli.jpg',
                          onTap: () => _open(context, const KundliScreen()),
                        ),
                        const SizedBox(width: 8),
                        QuickServiceTile(
                          label: 'Astrology\nBlog',
                          imageAsset: 'assets/images/categories/astrology_blog.jpg',
                          onTap: () => _open(context, const BlogListScreen()),
                        ),
                        const SizedBox(width: 8),
                        QuickServiceTile(
                          label: 'Astromall\n& Pooja',
                          imageAsset: 'assets/images/categories/astromall_pooja.jpg',
                          onTap: () => _open(context, const AstromallScreen()),
                        ),
                        const SizedBox(width: 8),
                        QuickServiceTile(
                          label: 'Vastu\nTips',
                          imageAsset: 'assets/images/categories/vastu.jpg',
                          onTap: () => _open(context, const VastuScreen()),
                        ),
                        const SizedBox(width: 8),
                        QuickServiceTile(
                          label: 'More',
                          fallbackIcon: Icons.grid_view_rounded,
                          onTap: () => _showMoreServicesSheet(context),
                        ),
                      ],
                    ),
                  ),
                  HomeSectionTitle(
                    icon: Icons.podcasts_rounded,
                    title: 'Live Astrologers',
                    actionLabel: 'See All',
                    onAction: () => _open(context, const LiveSessionsScreen()),
                  ),
                  SizedBox(
                    height: 222,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: displayLive.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) {
                        final astro = displayLive[i];
                        return LiveAstrologerCard(
                          astrologer: astro,
                          onProfileTap: () => _open(context, AstrologerProfileScreen(astrologer: astro)),
                          onChatTap: () => _open(context, ConsultationScreen(astrologer: astro, mode: 'chat')),
                          onCallTap: () => _open(context, ConsultationScreen(astrologer: astro, mode: 'call')),
                        );
                      },
                    ),
                  ),
                  HomeSectionTitle(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Featured Astrologers',
                    subtitle: 'Top-rated Vedic scholars',
                    actionLabel: 'See All',
                    onAction: () => onSwitchTab(1),
                  ),
                  SizedBox(
                    height: 148,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: displayFeatured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) {
                        final a = displayFeatured[i];
                        return InkWell(
                          onTap: () => _open(context, AstrologerProfileScreen(astrologer: a)),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 184,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppColors.authWhite,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFF3E4D6)),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF8C4612).withValues(alpha: 0.06),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipOval(
                                      child: Image.asset(
                                        astrologerStudioPortrait(a),
                                        width: 46,
                                        height: 46,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF4DC),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              'Celebrity',
                                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFFB36B00)),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Row(
                                            children: [
                                              const Icon(Icons.star_rounded, color: AppColors.authGold, size: 13),
                                              const SizedBox(width: 2),
                                              Text(
                                                a.rating.toStringAsFixed(1),
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.authText),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  ' • ${a.experienceYears}y',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 10.5, color: AppColors.authSecondaryText),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  a.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.authText),
                                ),
                                Text(
                                  a.specializations.join(', '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, color: AppColors.authSecondaryText),
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '₹${a.pricePerMin}/m',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.authPrimary),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.authLight,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Profile',
                                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.authDeep),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  HomeSectionTitle(
                    icon: Icons.wb_sunny_outlined,
                    title: 'Daily Horoscope',
                    subtitle: 'Select your Rashi',
                    actionLabel: 'Full View',
                    onAction: () => _open(context, const HoroscopeScreen()),
                  ),
                  SizedBox(
                    height: 84,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: state.horoscopes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final z = state.horoscopes[i];
                        return ZodiacSignCard(
                          sign: z,
                          selected: z.id == activeSign.id,
                          onTap: () => state.setSelectedSign(z.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => _open(context, const HoroscopeScreen()),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.authWhite,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFF3E4D6)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8C4612).withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/categories/daily_horoscope.jpg',
                              width: 80,
                              height: 76,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${activeSign.name} (${activeSign.sanskrit})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: AppColors.authText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.authLight,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'Lucky #${activeSign.luckyNumber}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.authDeep,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  activeSign.daily,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: AppColors.authSecondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.authBackground,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.authPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  HomeSectionTitle(
                    icon: Icons.calendar_today_outlined,
                    title: "Today's Panchang",
                    actionLabel: 'See Details',
                    onAction: () => _showPanchangDetails(context, state.panchang),
                  ),
                  InkWell(
                    onTap: () => _showPanchangDetails(context, state.panchang),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.authWhite,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFF3E4D6)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8C4612).withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _panchangCell(
                                  Icons.calendar_month_outlined,
                                  'Tithi',
                                  state.panchang['tithi']?.toString() ?? '',
                                ),
                              ),
                              Container(width: 1, height: 42, margin: const EdgeInsets.symmetric(horizontal: 10), color: const Color(0xFFF1E4D8)),
                              Expanded(
                                child: _panchangCell(
                                  Icons.star_border_rounded,
                                  'Nakshatra',
                                  state.panchang['nakshatra']?.toString() ?? '',
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18, color: Color(0xFFF1E4D8)),
                          Row(
                            children: [
                              Expanded(
                                child: _panchangCell(
                                  Icons.access_time_rounded,
                                  'Abhijit Muhurat',
                                  state.panchang['abhijit_muhurat']?.toString() ?? '',
                                  color: AppColors.success,
                                ),
                              ),
                              Container(width: 1, height: 42, margin: const EdgeInsets.symmetric(horizontal: 10), color: const Color(0xFFF1E4D8)),
                              Expanded(
                                child: _panchangCell(
                                  Icons.nightlight_round,
                                  'Rahu Kaal',
                                  state.panchang['rahu_kaal']?.toString() ?? '',
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  HomeSectionTitle(
                    icon: Icons.menu_book_outlined,
                    title: 'Latest from Blog',
                    actionLabel: 'See All',
                    onAction: () => _open(context, const BlogListScreen()),
                  ),
                  ...state.blogs.take(3).map(
                        (b) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () => _open(context, BlogDetailScreen(post: b)),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.authWhite,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFF3E4D6)),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF8C4612).withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      'assets/images/categories/astrology_blog.jpg',
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        StatusBadge(label: '${b.category} • ${b.views} views'),
                                        const SizedBox(height: 6),
                                        Text(
                                          b.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                            color: AppColors.authText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${b.author} • ${b.date}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11.5, color: AppColors.authSecondaryText),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  HomeSectionTitle(
                    icon: Icons.storefront_outlined,
                    title: 'Astromall & Pooja Services',
                    subtitle: 'Siddh Rudraksha, Gemstones & Live Rituals',
                    actionLabel: 'See All',
                    onAction: () => _open(context, const AstromallScreen()),
                  ),
                  SizedBox(
                    height: 178,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.mallItems.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) {
                        final item = state.mallItems[i];
                        return InkWell(
                          onTap: () => _open(context, AstromallScreen(initialCategory: item.category)),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 168,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.authWhite,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFF3E4D6)),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF8C4612).withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        'assets/images/categories/astromall_pooja.jpg',
                                        width: double.infinity,
                                        height: 76,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      left: 6,
                                      top: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.92),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          item.category,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.authDeep,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.authText,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${item.price}',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.authPrimary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.authLight,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.category == 'Pooja' ? 'Book' : 'Buy',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.authDeep,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panchangCell(IconData icon, String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: color ?? AppColors.authPrimary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.authSecondaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: color ?? AppColors.authText,
          ),
        ),
      ],
    );
  }
}

class AstrologersTab extends StatefulWidget {
  final VoidCallback? onBack;
  const AstrologersTab({super.key, this.onBack});

  @override
  State<AstrologersTab> createState() => _AstrologersTabState();
}

class _AstrologersTabState extends State<AstrologersTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  String _query = '';
  String _mode = 'all';
  String _filter = 'All';
  int _visibleCount = 10;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 180) {
      final total = context.read<AppState>().astrologers.length;
      if (_visibleCount < total) {
        setState(() => _visibleCount = (_visibleCount + 8).clamp(10, total));
      }
    }
  }

  List<Astrologer> _applyFilters(List<Astrologer> source) {
    var list = List<Astrologer>.from(source);
    if (_mode != 'all') {
      list = list.where((a) => a.modes.contains(_mode)).toList();
    }
    if (_filter == 'Online') {
      list = list.where((a) => a.online).toList();
    } else if (_filter == 'Relationship') {
      list = list
          .where((a) => a.specializations.any((s) {
                final low = s.toLowerCase();
                return low.contains('relationship') ||
                    low.contains('love') ||
                    low.contains('marriage') ||
                    low.contains('kundli matching');
              }))
          .toList();
    } else if (_filter != 'All') {
      final needle = _filter.toLowerCase();
      list = list
          .where((a) => a.specializations.any((s) => s.toLowerCase().contains(needle)))
          .toList();
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list
          .where((a) =>
              a.name.toLowerCase().contains(q) ||
              a.specializations.any((s) => s.toLowerCase().contains(q)) ||
              a.languages.any((l) => l.toLowerCase().contains(q)))
          .toList();
    }
    return list;
  }

  void _showSearchSuggestions() {
    const suggestions = [
      'Vedic Astrology',
      'Tarot Reading',
      'Numerology',
      'Vastu',
      'Career Astrology',
      'Kundli Matching',
      'KP Astrology',
      'Lal Kitab',
      'Hindi',
      'English',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.authBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const Text(
              'Popular Searches',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.authText),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a topic or language to filter verified Acharyas instantly.',
              style: TextStyle(fontSize: 12.5, color: AppColors.authSecondaryText),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions.map((tag) {
                return ActionChip(
                  label: Text(
                    tag,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.authText),
                  ),
                  backgroundColor: AppColors.authWhite,
                  side: const BorderSide(color: Color(0xFFE7CFC0)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _searchCtrl.text = tag;
                    setState(() {
                      _query = tag;
                      _visibleCount = 10;
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _startConsultation(Astrologer astro, String mode) {
    final state = context.read<AppState>();
    if (state.user.walletBalance <= 0) {
      showAppToast(context, 'Wallet balance is ₹0. Please recharge to start a $mode session.', isError: true);
      Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ConsultationScreen(astrologer: astro, mode: mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final filtered = _applyFilters(state.astrologers);
    final displayCount = filtered.length < _visibleCount ? filtered.length : _visibleCount;
    final visibleList = filtered.take(displayCount).toList();

    return ColoredBox(
      color: AppColors.authBackground,
      child: Column(
        children: [
          AstrologersHeader(
            walletBalance: state.user.walletBalance,
            expertCount: filtered.length,
            onBack: () {
              if (widget.onBack != null) {
                widget.onBack!();
              } else {
                Navigator.of(context).maybePop();
              }
            },
            onWalletTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            ),
          ),
          AstrologersSearchField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() {
              _query = v;
              _visibleCount = 10;
            }),
            onVoiceOrSuggest: _showSearchSuggestions,
          ),
          const SizedBox(height: 12),
          AstrologersFilterChips(
            selected: _filter,
            onSelected: (f) => setState(() {
              _filter = f;
              _visibleCount = 10;
            }),
          ),
          const SizedBox(height: 8),
          AstrologersModeTabs(
            selectedMode: _mode,
            onModeChanged: (m) => setState(() {
              _mode = m;
              _visibleCount = 10;
            }),
          ),
          Expanded(
            child: filtered.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching astrologers',
                        description: 'Try clearing your search or switching expertise & mode filters.',
                        actionLabel: 'Reset Filters',
                        onAction: () {
                          _searchCtrl.clear();
                          setState(() {
                            _query = '';
                            _mode = 'all';
                            _filter = 'All';
                            _visibleCount = 10;
                          });
                        },
                      ),
                    ],
                  )
                : RefreshIndicator(
                    color: AppColors.authPrimary,
                    onRefresh: () => state.syncFromBackend(),
                    child: ListView.separated(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: visibleList.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) {
                        if (i == visibleList.length) {
                          if (displayCount < filtered.length) {
                            return Center(
                              child: OutlinedButton.icon(
                                onPressed: () => setState(
                                  () => _visibleCount = (_visibleCount + 8).clamp(10, filtered.length),
                                ),
                                icon: const Icon(Icons.expand_more_rounded, color: AppColors.authPrimary),
                                label: Text(
                                  'Load More (${filtered.length - displayCount} remaining)',
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.authPrimary),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFE7CFC0)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: Text(
                                'Showing all ${filtered.length} verified experts',
                                style: const TextStyle(fontSize: 12, color: AppColors.authSecondaryText),
                              ),
                            ),
                          );
                        }

                        final astro = visibleList[i];
                        final saved = state.savedAstrologerIds.contains(astro.id);
                        return AstrologerListingCard(
                          astrologer: astro,
                          activeMode: _mode,
                          isFavorite: saved,
                          onProfileTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AstrologerProfileScreen(astrologer: astro)),
                          ),
                          onToggleFavorite: () => state.toggleSaveAstrologer(astro.id),
                          onChatTap: () => _startConsultation(astro, 'chat'),
                          onCallTap: () => _startConsultation(astro, 'call'),
                          onVideoTap: () => _startConsultation(astro, 'video'),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Consultations & Chat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Recent Sessions'),
          ...state.consultations.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () {
                  final astro = state.astrologers.firstWhere((a) => a.id == c.astrologerId, orElse: () => state.astrologers.first);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ConsultationScreen(astrologer: astro, mode: c.mode)));
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(c.astrologerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                        StatusBadge(label: '${c.mode.toUpperCase()} • ${c.durationMins}m'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(c.lastMessage, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            color: state.palette.light,
            borderColor: state.palette.softBorder,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Pass Membership', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text('Chat with Astrologer for Free everyday', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(96, 38)),
                  child: const Text('Buy Now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {'title': 'Kundli / Birth Chart', 'sub': 'Lagna D1, Navamsa D9, Dosha & Dasha', 'img': 'assets/images/categories/free_kundli.jpg', 'page': const KundliScreen()},
      {'title': 'Kundli Matching', 'sub': '36-Point Ashtakoot Gun Milan', 'img': 'assets/images/categories/kundli_matching.jpg', 'page': const KundliMatchingScreen()},
      {'title': 'Daily Horoscope', 'sub': 'Yesterday, Today & Tomorrow', 'img': 'assets/images/categories/daily_horoscope.jpg', 'page': const HoroscopeScreen()},
      {'title': 'Tarot Reading', 'sub': '3-Card Intuitive Spread', 'img': 'assets/images/categories/tarot_reading.jpg', 'page': const TarotScreen()},
      {'title': 'Numerology', 'sub': 'Mulank & Bhagyank Calculator', 'img': 'assets/images/categories/numerology.jpg', 'page': const NumerologyScreen()},
      {'title': 'Vastu Consultation', 'sub': '8-Direction Home & Office Harmony', 'img': 'assets/images/categories/vastu.jpg', 'page': const VastuScreen()},
      {'title': 'Ask a Question', 'sub': 'Written Prashna Report (₹99)', 'img': 'assets/images/categories/free_kundli.jpg', 'page': const AskQuestionScreen()},
      {'title': 'Astromall & Book a Pooja', 'sub': 'Healing, Pooja, Yantra & Rudraksha', 'img': 'assets/images/categories/astromall_pooja.jpg', 'page': const AstromallScreen()},
      {'title': 'Astrology Blog', 'sub': 'Vedic & Tarot articles', 'img': 'assets/images/categories/astrology_blog.jpg', 'page': const BlogListScreen()},
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Reports & Services', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...services.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => s['page'] as Widget)),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        s['img'] as String,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(s['sub'] as String, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.mutedText),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('My Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: state.palette.primary,
                  child: Text(state.user.name[0], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.user.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                      Text(state.user.phone, style: const TextStyle(color: AppColors.secondaryText)),
                      const SizedBox(height: 4),
                      StatusBadge(label: 'Birth: ${state.user.dob} • ${state.user.pob}'),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: state.palette.deep),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            color: state.palette.light,
            borderColor: state.palette.softBorder,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Swami Astro Wallet', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: state.palette.deep)),
                      Text('₹${state.user.walletBalance}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
                  child: const Text('Add Money'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _menu(context, Icons.receipt_long_outlined, 'Order History', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()))),
                _menu(context, Icons.calendar_today_outlined, 'Booking History', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingHistoryScreen()))),
                _menu(context, Icons.favorite_border, 'Saved Astrologers', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedAstrologersScreen()))),
                _menu(context, Icons.auto_awesome_outlined, 'My Kundli', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KundliScreen()))),
                _menu(context, Icons.notifications_outlined, 'Notifications', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
                _menu(context, Icons.language_outlined, 'Language Settings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen()))),
                _menu(context, Icons.help_outline, 'Help & Support', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()))),
                _menu(context, Icons.privacy_tip_outlined, 'Privacy Policy', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await state.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: context.watch<AppState>().palette.deep),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.mutedText),
      onTap: onTap,
    );
  }
}

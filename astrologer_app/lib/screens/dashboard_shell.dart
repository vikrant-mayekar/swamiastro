import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/screens/admin_screens.dart';
import 'package:swami_astro_acharya/screens/portal_tabs.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

class AstrologerDashboardShell extends StatefulWidget {
  const AstrologerDashboardShell({super.key});

  @override
  State<AstrologerDashboardShell> createState() => _AstrologerDashboardShellState();
}

class _AstrologerDashboardShellState extends State<AstrologerDashboardShell> {
  int _tabIndex = 0;
  String _consultationsFilter = 'All';

  void _navigateToConsultations(String filter) {
    setState(() {
      _consultationsFilter = filter;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    if (state.isPureAdmin) {
      return const AdminControlCenter(embedded: true);
    }

    final pendingIncoming = state.pendingIncomingSession;

    final tabs = [
      AstrologerHomeTab(
        onOpenConsultationsFilter: _navigateToConsultations,
        onOpenEarnings: () => setState(() => _tabIndex = 3),
        onOpenProfile: () => setState(() => _tabIndex = 4),
      ),
      ConsultationsTab(initialFilter: _consultationsFilter),
      const CustomersTab(),
      const EarningsTab(),
      const ProfileSettingsTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          IndexedStack(index: _tabIndex, children: tabs),
          if (pendingIncoming != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _IncomingConsultationCard(session: pendingIncoming),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.lightOrange,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryOrange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent_rounded, color: AppColors.primaryOrange),
            label: 'Consultations',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded, color: AppColors.primaryOrange),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryOrange),
            label: 'Earnings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primaryOrange),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class AstrologerHomeTab extends StatefulWidget {
  final ValueChanged<String> onOpenConsultationsFilter;
  final VoidCallback onOpenEarnings;
  final VoidCallback onOpenProfile;

  const AstrologerHomeTab({
    super.key,
    required this.onOpenConsultationsFilter,
    required this.onOpenEarnings,
    required this.onOpenProfile,
  });

  @override
  State<AstrologerHomeTab> createState() => _AstrologerHomeTabState();
}

class _AstrologerHomeTabState extends State<AstrologerHomeTab> {
  String _chartRange = 'daily';

  void _showNotificationsSheet(BuildContext context, DashboardPayload dash, AcharyaProfile astro) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Acharya Alerts & Schedule',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.lightOrange,
                child: Icon(Icons.notifications_active_rounded, color: AppColors.primaryOrange),
              ),
              title: Text(
                '${dash.incomingRequests} Live Consultation Request(s)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('Current availability: ${astro.statusText}'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.successSoft,
                child: Icon(Icons.event_available_rounded, color: AppColors.success),
              ),
              title: Text(
                '${dash.upcomingBookings.length} Upcoming Scheduled Session(s)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                dash.upcomingBookings.isNotEmpty
                    ? '${dash.upcomingBookings.first['date']} • ${dash.upcomingBookings.first['slot']}'
                    : 'No upcoming scheduled bookings',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _stateColor(String state) {
    return switch (state) {
      'online' => AppColors.success,
      'in_consultation' => AppColors.primaryOrange,
      'busy' => AppColors.warning,
      _ => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final astro = state.profile;
    final dash = state.dashboard;

    if (astro == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange));
    }

    final points = dash.earningsChart[_chartRange] ?? const <ChartBarPoint>[];
    final maxAmount = points.fold<int>(100, (prev, p) => p.amount > prev ? p.amount : prev);

    return RefreshIndicator(
      color: AppColors.primaryOrange,
      onRefresh: state.loadPortalData,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.brandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -36,
                    top: -26,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.16,
                        child: Image.asset(
                          'assets/images/auth/02-zodiac-wheel.png',
                          width: 150,
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: widget.onOpenProfile,
                                borderRadius: BorderRadius.circular(30),
                                child: AstroAvatarImage(
                                  avatarUrl: astro.avatarUrl,
                                  name: astro.name,
                                  size: 46,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Namaste, ${astro.name}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                        if (astro.verified) ...[
                                          const SizedBox(width: 5),
                                          const Icon(
                                            Icons.verified_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${astro.specializations.first} • ★ ${astro.rating.toStringAsFixed(1)} (${astro.reviewsCount})',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: widget.onOpenEarnings,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.account_balance_wallet_outlined,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '₹${state.earnings.availablePayoutBalance}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _showNotificationsSheet(context, dash, astro),
                                icon: Badge(
                                  isLabelVisible: dash.incomingRequests > 0,
                                  label: Text('${dash.incomingRequests}'),
                                  child: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: AppTheme.softShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _stateColor(astro.availabilityState),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Availability Status: ${astro.statusText}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      value: astro.online,
                                      activeThumbColor: AppColors.success,
                                      onChanged: (val) =>
                                          state.updateAvailability(val ? 'online' : 'offline'),
                                    ),
                                  ],
                                ),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    ('online', 'Online'),
                                    ('busy', 'Busy'),
                                    ('offline', 'Offline'),
                                  ].map((entry) {
                                    final key = entry.$1;
                                    final label = entry.$2;
                                    final active = astro.availabilityState == key;
                                    return ChoiceChip(
                                      label: Text(label),
                                      selected: active,
                                      selectedColor: _stateColor(key),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: active ? Colors.white : AppColors.textPrimary,
                                      ),
                                      onSelected: (_) => state.updateAvailability(key),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.lastError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.errorSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      state.lastError!,
                      style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
                // Promotional Consultation Banner matching User App hero banner
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFFFFF4E6), Color(0xFFFFE5CA)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.softPeach),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Swami Astro Acharya Desk',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                color: AppColors.onboardingText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Chat ₹${astro.chatRate} • Call ₹${astro.callRate} • Video ₹${astro.videoRate}/min',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepOrange,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () => widget.onOpenConsultationsFilter('Incoming'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: const Text('Live Queue →', style: TextStyle(fontSize: 12.5)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/auth/03-kundli-book-diya.png',
                          width: 84,
                          height: 84,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.hasAnyAdminAccess) ...[
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: AppColors.primaryOrange, width: 1.4),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.lightOrange,
                        child: Icon(Icons.admin_panel_settings_rounded, color: AppColors.primaryOrange),
                      ),
                      title: const Text(
                        'Admin Control Center (RBAC)',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${state.permissions.length} permission(s) granted • Open Admin Desk',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.primaryOrange),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminControlCenter(embedded: false)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const Text(
                  'Dashboard Metrics',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _StatCard(
                          width: cardWidth,
                          label: "Today's Earnings",
                          value: '₹${dash.todayEarnings}',
                          icon: Icons.today_rounded,
                          accent: AppColors.success,
                        ),
                        _StatCard(
                          width: cardWidth,
                          label: 'Total Net Earnings',
                          value: '₹${dash.totalEarnings}',
                          icon: Icons.currency_rupee_rounded,
                          accent: AppColors.primaryOrange,
                        ),
                        _StatCard(
                          width: cardWidth,
                          label: 'Total Consultations',
                          value: '${dash.totalConsultations}',
                          icon: Icons.support_agent_rounded,
                          accent: AppColors.secondaryOrange,
                        ),
                        _StatCard(
                          width: cardWidth,
                          label: 'Total Minutes',
                          value: '${dash.totalMinutes} min',
                          icon: Icons.timer_outlined,
                          accent: AppColors.deepOrange,
                        ),
                        _StatCard(
                          width: cardWidth,
                          label: 'Average Rating',
                          value: '★ ${dash.averageRating.toStringAsFixed(1)}',
                          icon: Icons.star_rounded,
                          accent: AppColors.accentGold,
                        ),
                        _StatCard(
                          width: cardWidth,
                          label: 'Total Customers',
                          value: '${dash.totalCustomers}',
                          icon: Icons.groups_rounded,
                          accent: AppColors.primaryOrange,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Quick Actions',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _QuickActionTile(
                          width: width,
                          icon: Icons.call_rounded,
                          imageAsset: 'assets/images/categories/free_kundli.jpg',
                          title: 'Incoming Calls',
                          subtitle: 'Audio consultation queue',
                          onTap: () => widget.onOpenConsultationsFilter('Audio'),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.chat_bubble_rounded,
                          imageAsset: 'assets/images/categories/daily_horoscope.jpg',
                          title: 'Incoming Chats',
                          subtitle: 'Live seeker messages',
                          onTap: () => widget.onOpenConsultationsFilter('Chat'),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.videocam_rounded,
                          imageAsset: 'assets/images/categories/vastu.jpg',
                          title: 'Video Consultations',
                          subtitle: 'Face-to-face Kundli',
                          onTap: () => widget.onOpenConsultationsFilter('Video'),
                        ),
                        _QuickActionTile(
                          width: width,
                          icon: Icons.history_rounded,
                          imageAsset: 'assets/images/categories/tarot_reading.jpg',
                          title: 'Consultation History',
                          subtitle: 'All past sessions',
                          onTap: () => widget.onOpenConsultationsFilter('All'),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Earnings Trend',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Wrap(
                            spacing: 4,
                            children: ['daily', 'weekly', 'monthly'].map((range) {
                              final active = _chartRange == range;
                              return InkWell(
                                onTap: () => setState(() => _chartRange = range),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: active ? AppColors.primaryOrange : AppColors.lightOrange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    range[0].toUpperCase() + range.substring(1),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: active ? Colors.white : AppColors.deepOrange,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (points.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              'Completed consultations will chart your net earnings here.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 126,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: points.map((pt) {
                              final ratio = maxAmount > 0 ? (pt.amount / maxAmount).clamp(0.08, 1.0) : 0.1;
                              return Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₹${pt.amount}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      height: 76 * ratio,
                                      margin: const EdgeInsets.symmetric(horizontal: 6),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.brandGradient,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      pt.label,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Performance Overview',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _PerfPill('Completion', '${dash.completionRate}%')),
                          Expanded(child: _PerfPill('Avg', '${dash.avgDurationMins}m')),
                          Expanded(child: _PerfPill('Response', dash.responseTimeLabel)),
                          Expanded(child: _PerfPill('Repeat', '${dash.repeatCustomersPct}%')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Recent Customers',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                if (dash.recentCustomers.isEmpty)
                  const Text(
                    'No recent consultations yet.',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...dash.recentCustomers.map((rc) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.lightOrange,
                              child: Text(
                                (rc['name'] ?? 'S').toString()[0].toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primaryOrange,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (rc['name'] ?? 'Seeker').toString(),
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    '${rc['sessions_count']} session(s) • ${rc['total_minutes']} min • ${rc['last_seen_at']}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${rc['net_earnings']}',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )),
                const SizedBox(height: 14),
                const Text(
                  'Upcoming Scheduled Bookings',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                if (dash.upcomingBookings.isEmpty)
                  const Text(
                    'No upcoming appointments scheduled.',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...dash.upcomingBookings.map((b) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event_available_rounded, color: AppColors.primaryOrange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${b['user']?['name'] ?? 'Customer'} • ${b['mode']} (${b['booking_code']})',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    '${b['date']} @ ${b['slot']} • ${b['duration_mins']} min',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${b['price']}',
                              style: const TextStyle(
                                color: AppColors.primaryOrange,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingConsultationCard extends StatefulWidget {
  final ConsultationSession session;

  const _IncomingConsultationCard({required this.session});

  @override
  State<_IncomingConsultationCard> createState() => _IncomingConsultationCardState();
}

class _IncomingConsultationCardState extends State<_IncomingConsultationCard> {
  Timer? _timeoutTimer;
  int _secondsLeft = 30;
  bool _handling = false;

  @override
  void initState() {
    super.initState();
    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        _timeoutTimer?.cancel();
        context.read<AstrologerState>().dismissIncomingPrompt(widget.session.id);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AstrologerState>();
    final customerName = widget.session.customer?.name ?? 'Customer #${widget.session.userId}';
    final modeTitle = widget.session.mode == 'video'
        ? 'Incoming Video Consultation'
        : (widget.session.mode == 'call' ? 'Incoming Audio Call' : 'Incoming Live Chat');

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppTheme.deepGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: Icon(
                    widget.session.mode == 'video'
                        ? Icons.videocam_rounded
                        : (widget.session.mode == 'call' ? Icons.call_rounded : Icons.chat_rounded),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        modeTitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        customerName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Rate: ₹${widget.session.ratePerMin}/min • Auto-dismiss in $_secondsLeft s',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 11.5,
                        ),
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
                  child: OutlinedButton.icon(
                    onPressed: _handling
                        ? null
                        : () async {
                            setState(() => _handling = true);
                            await state.rejectConsultation(widget.session.id);
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    icon: const Icon(Icons.call_end_rounded, size: 18),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _handling
                        ? null
                        : () async {
                            setState(() => _handling = true);
                            final accepted = await state.acceptConsultation(widget.session.id);
                            if (context.mounted && accepted != null) {
                              await openSessionScreen(context, accepted);
                            } else if (mounted) {
                              setState(() => _handling = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: accent.withValues(alpha: 0.14),
                child: Icon(icon, color: accent, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final double width;
  final IconData icon;
  final String? imageAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.width,
    required this.icon,
    this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.softPeach),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (imageAsset != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      imageAsset!,
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.lightOrange,
                        child: Icon(icon, color: AppColors.primaryOrange, size: 19),
                      ),
                    ),
                  )
                else
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.lightOrange,
                    child: Icon(icon, color: AppColors.primaryOrange, size: 19),
                  ),
                const Spacer(),
                Icon(icon, color: AppColors.primaryOrange, size: 18),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerfPill extends StatelessWidget {
  final String label;
  final String value;

  const _PerfPill(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: AppColors.primaryOrange,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

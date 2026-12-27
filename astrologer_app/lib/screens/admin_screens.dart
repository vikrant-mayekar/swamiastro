import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

class _AdminSectionSpec {
  final String key;
  final String label;
  final IconData icon;

  const _AdminSectionSpec(this.key, this.label, this.icon);
}

class AdminControlCenter extends StatefulWidget {
  final bool embedded;

  const AdminControlCenter({super.key, this.embedded = true});

  @override
  State<AdminControlCenter> createState() => _AdminControlCenterState();
}

class _AdminControlCenterState extends State<AdminControlCenter> {
  String _selectedKey = 'overview';

  List<_AdminSectionSpec> _authorizedSections(AstrologerState state) {
    final list = <_AdminSectionSpec>[];
    if (state.hasPermission('admin.dashboard.view')) {
      list.add(const _AdminSectionSpec('overview', 'Overview', Icons.dashboard_rounded));
    }
    if (state.hasAnyPermission(['astrologers.kyc.review', 'astrologers.manage'])) {
      list.add(const _AdminSectionSpec('astrologers', 'KYC & Acharyas', Icons.verified_user_rounded));
    }
    if (state.hasPermission('payouts.manage')) {
      list.add(const _AdminSectionSpec('payouts', 'Payouts', Icons.payments_rounded));
    }
    if (state.hasPermission('users.manage')) {
      list.add(const _AdminSectionSpec('users', 'Users & Wallets', Icons.manage_accounts_rounded));
    }
    if (state.hasPermission('consultations.monitor')) {
      list.add(const _AdminSectionSpec('monitor', 'Live Monitor', Icons.sensors_rounded));
    }
    if (state.hasAnyPermission(['content.manage', 'support.manage'])) {
      list.add(const _AdminSectionSpec('content_support', 'Content & Help', Icons.campaign_rounded));
    }
    if (state.hasPermission('roles.manage')) {
      list.add(const _AdminSectionSpec('roles', 'Roles & RBAC', Icons.admin_panel_settings_rounded));
    }
    if (list.isEmpty) {
      list.add(const _AdminSectionSpec('overview', 'Overview', Icons.dashboard_rounded));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final sections = _authorizedSections(state);
    final activeSection = sections.any((s) => s.key == _selectedKey)
        ? _selectedKey
        : sections.first.key;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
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
                    right: -34,
                    top: -24,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.16,
                        child: Image.asset(
                          'assets/images/auth/02-zodiac-wheel.png',
                          width: 140,
                          height: 140,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (!widget.embedded) ...[
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Container(
                                width: 40,
                                height: 40,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.2),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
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
                                    Text(
                                      'Admin Control Center',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      '${state.userName.isNotEmpty ? state.userName : 'Admin'} • ${state.roles.isNotEmpty ? state.roles.join(', ').toUpperCase() : state.userRole.toUpperCase()}',
                                      maxLines: 1,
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
                              IconButton(
                                onPressed: state.loadAdminDashboardData,
                                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                                tooltip: 'Refresh Admin Data',
                              ),
                              if (widget.embedded)
                                IconButton(
                                  onPressed: state.logout,
                                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                                  tooltip: 'Logout',
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 38,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: sections.map((sec) {
                                  final active = sec.key == activeSection;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => setState(() => _selectedKey = sec.key),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: active ? Colors.white : Colors.white.withValues(alpha: 0.18),
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(
                                            color: active ? Colors.white : Colors.white.withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              sec.icon,
                                              size: 15,
                                              color: active ? AppColors.primaryOrange : Colors.white,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              sec.label,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: active ? AppColors.primaryOrange : Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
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
          Expanded(
            child: switch (activeSection) {
              'astrologers' => const _AdminAstrologersView(),
              'payouts' => const _AdminPayoutsView(),
              'users' => const _AdminUsersView(),
              'monitor' => const _AdminMonitorView(),
              'content_support' => const _AdminContentSupportView(),
              'roles' => const _AdminRolesView(),
              _ => _AdminOverviewView(
                  sections: sections,
                  onSelectSection: (key) => setState(() => _selectedKey = key),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _AdminOverviewView extends StatelessWidget {
  final List<_AdminSectionSpec> sections;
  final ValueChanged<String> onSelectSection;

  const _AdminOverviewView({
    required this.sections,
    required this.onSelectSection,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final ov = state.adminOverview;

    return RefreshIndicator(
      color: AppColors.primaryOrange,
      onRefresh: state.loadAdminDashboardData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF4E6), Color(0xFFFFE5CA)],
              ),
              borderRadius: BorderRadius.circular(22),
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
                        'RBAC Access Scope',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: AppColors.onboardingText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.permissions.length} active permission(s) • ${sections.length} unlocked module(s)',
                        style: const TextStyle(
                          color: AppColors.deepOrange,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: AppColors.primaryOrange,
                  child: Icon(Icons.security_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Platform Telemetry',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (_, constraints) {
              final w = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _AdminStatTile(w, 'Gross Revenue', '₹${ov.grossRevenue}', Icons.currency_rupee_rounded, AppColors.primaryOrange),
                  _AdminStatTile(w, 'Commission Net', '₹${ov.platformCommissionRevenue}', Icons.trending_up_rounded, AppColors.success),
                  _AdminStatTile(w, 'Pending KYC', '${ov.pendingKyc}', Icons.pending_actions_rounded, AppColors.warning),
                  _AdminStatTile(w, 'Pending Payouts', '₹${ov.pendingPayoutAmount}', Icons.payments_outlined, AppColors.deepOrange),
                  _AdminStatTile(w, 'Online Acharyas', '${ov.onlineAstrologers}/${ov.totalAstrologers}', Icons.podcasts_rounded, AppColors.success),
                  _AdminStatTile(w, 'Seekers / Tickets', '${ov.totalUsers} / ${ov.openTickets}', Icons.groups_rounded, AppColors.primaryOrange),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Authorized Admin Modules',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...sections.where((s) => s.key != 'overview').map((sec) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.lightOrange,
                      child: Icon(sec.icon, color: AppColors.primaryOrange, size: 20),
                    ),
                    title: Text(sec.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Text('Tap to open management workspace', style: TextStyle(fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primaryOrange),
                    onTap: () => onSelectSection(sec.key),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _AdminAstrologersView extends StatefulWidget {
  const _AdminAstrologersView();

  @override
  State<_AdminAstrologersView> createState() => _AdminAstrologersViewState();
}

class _AdminAstrologersViewState extends State<_AdminAstrologersView> {
  String _status = 'all';
  String _search = '';

  void _openVerifyDialog(BuildContext context, AcharyaProfile astro, String targetStatus) {
    final noteCtrl = TextEditingController(
      text: targetStatus == 'approved'
          ? 'KYC documents & credentials verified by Admin Desk.'
          : 'Please re-upload a clear Gov ID & PAN scan.',
    );
    showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
        title: Text('${targetStatus == 'approved' ? 'Approve' : 'Reject'} ${astro.name}?'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Reviewer Note'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final state = context.read<AstrologerState>();
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(dlg).pop();
              final msg = await state.verifyAstrologerKyc(astro.id, targetStatus, noteCtrl.text.trim());
              if (msg != null) {
                messenger.showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            child: Text(targetStatus == 'approved' ? 'Approve KYC' : 'Reject KYC'),
          ),
        ],
      ),
    );
  }

  void _openRatesDialog(BuildContext context, AcharyaProfile astro) {
    final commCtrl = TextEditingController(text: '${astro.commissionRate}');
    final chatCtrl = TextEditingController(text: '${astro.chatRate}');
    final callCtrl = TextEditingController(text: '${astro.callRate}');
    final videoCtrl = TextEditingController(text: '${astro.videoRate}');

    showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
        title: Text('Rates & Commission • ${astro.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: commCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Platform Commission %'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: chatCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Chat ₹/min'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: callCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Call ₹/min'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: videoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Video ₹/min'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final state = context.read<AstrologerState>();
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(dlg).pop();
              final msg = await state.updateAdminAstroSettings(astro.id, {
                'commission_rate': int.tryParse(commCtrl.text.trim()) ?? astro.commissionRate,
                'price_per_min': int.tryParse(chatCtrl.text.trim()) ?? astro.chatRate,
                'call_rate_per_minute': int.tryParse(callCtrl.text.trim()) ?? astro.callRate,
                'video_price_per_min': int.tryParse(videoCtrl.text.trim()) ?? astro.videoRate,
              });
              if (msg != null) {
                messenger.showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final canKyc = state.hasPermission('astrologers.kyc.review');
    final canEditRates = state.hasPermission('astrologers.manage');

    final list = state.adminAstrologers.where((a) {
      if (_status == 'pending' && a.verificationStatus != 'submitted' && a.verificationStatus != 'under_review') {
        return false;
      }
      if (_status == 'approved' && a.verificationStatus != 'approved') return false;
      if (_status == 'rejected' && a.verificationStatus != 'rejected') return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        if (!a.name.toLowerCase().contains(q) &&
            !a.city.toLowerCase().contains(q) &&
            !(a.panNumber ?? '').toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v.trim()),
          decoration: const InputDecoration(
            hintText: 'Search astrologer name, city or PAN...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [('all', 'All'), ('pending', 'Pending KYC'), ('approved', 'Approved'), ('rejected', 'Rejected')].map((e) {
              final active = _status == e.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.$2),
                  selected: active,
                  selectedColor: AppColors.primaryOrange,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _status = e.$1),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        ...list.map((astro) => Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                      AstroAvatarImage(avatarUrl: astro.avatarUrl, name: astro.name, size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(astro.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            Text(
                              '${astro.city} • PAN: ${astro.panNumber ?? 'N/A'}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      _StatusChip(astro.verificationStatus.toUpperCase()),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Commission: ${astro.commissionRate}% • Rates: ₹${astro.chatRate}/₹${astro.callRate}/₹${astro.videoRate} • Gov ID: ${astro.govIdNumber ?? 'N/A'}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (canKyc && astro.verificationStatus != 'approved')
                        ElevatedButton.icon(
                          onPressed: () => _openVerifyDialog(context, astro, 'approved'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          icon: const Icon(Icons.verified_rounded, size: 16),
                          label: const Text('Approve KYC', style: TextStyle(fontSize: 12)),
                        ),
                      if (canKyc && astro.verificationStatus != 'rejected')
                        OutlinedButton.icon(
                          onPressed: () => _openVerifyDialog(context, astro, 'rejected'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: const Text('Reject KYC', style: TextStyle(fontSize: 12)),
                        ),
                      if (canEditRates)
                        OutlinedButton.icon(
                          onPressed: () => _openRatesDialog(context, astro),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryOrange,
                            side: const BorderSide(color: AppColors.primaryOrange),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          icon: const Icon(Icons.tune_rounded, size: 16),
                          label: const Text('Rates & Fee', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _AdminPayoutsView extends StatefulWidget {
  const _AdminPayoutsView();

  @override
  State<_AdminPayoutsView> createState() => _AdminPayoutsViewState();
}

class _AdminPayoutsViewState extends State<_AdminPayoutsView> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final items = state.adminPayouts.where((p) {
      if (_filter == 'all') return true;
      return (p['status'] ?? '').toString() == _filter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['all', 'Processing', 'Settled', 'Rejected'].map((f) {
              final active = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f == 'all' ? 'All' : f),
                  selected: active,
                  selectedColor: AppColors.primaryOrange,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No payout requests matching filter.')),
          )
        else
          ...items.map((p) {
            final status = (p['status'] ?? 'Processing').toString();
            final astroName = (p['astrologer']?['name'] ?? 'Acharya').toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${p['payout_code']} • $astroName',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '₹${p['net_amount']}',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p['bank_summary']} • Fee ₹${p['commission_amount']}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _StatusChip(status),
                      if (status == 'Processing') ...[
                        TextButton(
                          onPressed: () => state.processAdminPayout((p['id'] as num).toInt(), 'Rejected'),
                          child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                        ),
                        ElevatedButton(
                          onPressed: () => state.processAdminPayout((p['id'] as num).toInt(), 'Settled'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                          child: const Text('Settle Payout'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _AdminUsersView extends StatefulWidget {
  const _AdminUsersView();

  @override
  State<_AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<_AdminUsersView> {
  String _search = '';

  void _openWalletDialog(BuildContext context, AdminUserEntry user) {
    final amtCtrl = TextEditingController(text: '100');
    final reasonCtrl = TextEditingController(text: 'Admin support bonus');
    String type = 'credit';

    showDialog(
      context: context,
      builder: (dlg) => StatefulBuilder(
        builder: (dlgCtx, setLocal) => AlertDialog(
          title: Text('Wallet • ${user.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Credit +')),
                      selected: type == 'credit',
                      selectedColor: AppColors.success,
                      onSelected: (_) => setLocal(() => type = 'credit'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Debit -')),
                      selected: type == 'debit',
                      selectedColor: AppColors.error,
                      onSelected: (_) => setLocal(() => type = 'debit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (₹)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Reason'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final state = context.read<AstrologerState>();
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(dlg).pop();
                final msg = await state.adjustAdminWallet(
                  user.id,
                  int.tryParse(amtCtrl.text.trim()) ?? 0,
                  type,
                  reasonCtrl.text.trim(),
                );
                if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final users = state.adminUsers.where((u) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return u.name.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v.trim()),
          decoration: const InputDecoration(
            hintText: 'Search users by name, phone or email...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        ...users.map((u) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: u.isSuspended ? AppColors.error : AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              '+91 ${u.phone} • ${u.role.toUpperCase()}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${u.walletBalance}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryOrange,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openWalletDialog(context, u),
                        icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                        label: const Text('Adjust Wallet', style: TextStyle(fontSize: 12)),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => state.toggleSuspendUser(u.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: u.isSuspended ? AppColors.success : AppColors.error,
                        ),
                        icon: Icon(u.isSuspended ? Icons.lock_open_rounded : Icons.block_rounded, size: 16),
                        label: Text(u.isSuspended ? 'Reactivate' : 'Suspend', style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _AdminMonitorView extends StatefulWidget {
  const _AdminMonitorView();

  @override
  State<_AdminMonitorView> createState() => _AdminMonitorViewState();
}

class _AdminMonitorViewState extends State<_AdminMonitorView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Consultations'),
              selected: _tab == 0,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(color: _tab == 0 ? Colors.white : AppColors.textPrimary),
              onSelected: (_) => setState(() => _tab = 0),
            ),
            ChoiceChip(
              label: const Text('Bookings'),
              selected: _tab == 1,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(color: _tab == 1 ? Colors.white : AppColors.textPrimary),
              onSelected: (_) => setState(() => _tab = 1),
            ),
            ChoiceChip(
              label: const Text('Mall Orders'),
              selected: _tab == 2,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(color: _tab == 2 ? Colors.white : AppColors.textPrimary),
              onSelected: (_) => setState(() => _tab = 2),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_tab == 0)
          ...state.adminConsultations.map((c) {
            final live = c['call_state'] == 'ringing' || c['call_state'] == 'connected';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: live ? AppColors.primaryOrange : AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${c['user']?['name'] ?? 'Seeker'} ↔ ${c['astrologer']?['name'] ?? 'Acharya'}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${(c['mode'] ?? '').toString().toUpperCase()} • ${c['status']} • ₹${c['cost']}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (live)
                    TextButton(
                      onPressed: () => state.forceEndAdminConsultation((c['id'] as num).toInt()),
                      child: const Text('Force End', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            );
          })
        else if (_tab == 1)
          ...state.adminBookings.map((b) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${b['booking_code']} • ${b['user']?['name'] ?? ''} with ${b['astrologer']?['name'] ?? ''} (${b['date']} ${b['slot']})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ))
        else
          ...state.adminOrders.map((o) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${o['order_code']} • ${o['title']} • ₹${o['amount']} (${o['status']})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              )),
      ],
    );
  }
}

class _AdminContentSupportView extends StatelessWidget {
  const _AdminContentSupportView();

  void _openNewBlogDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final excerptCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Vedic Jyotish');
    final bodyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
        title: const Text('Publish Astrology Blog'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              TextField(controller: excerptCtrl, decoration: const InputDecoration(labelText: 'Excerpt')),
              const SizedBox(height: 8),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
              const SizedBox(height: 8),
              TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Article Content')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final state = context.read<AstrologerState>();
              Navigator.of(dlg).pop();
              await state.createAdminBlog({
                'title': titleCtrl.text.trim(),
                'excerpt': excerptCtrl.text.trim(),
                'category': catCtrl.text.trim(),
                'body': bodyCtrl.text.trim(),
              });
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  void _openBroadcastDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
        title: const Text('Broadcast App Notification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Alert Title')),
            const SizedBox(height: 8),
            TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final state = context.read<AstrologerState>();
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(dlg).pop();
              final msg = await state.broadcastAdminNotice(titleCtrl.text.trim(), bodyCtrl.text.trim());
              if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
            },
            child: const Text('Broadcast'),
          ),
        ],
      ),
    );
  }

  void _openAnswerDialog(BuildContext context, Map<String, dynamic> q) {
    final ansCtrl = TextEditingController(text: (q['answer'] ?? '').toString());
    showDialog(
      context: context,
      builder: (dlg) => AlertDialog(
        title: const Text('Answer Seeker Question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text((q['question'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(controller: ansCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Acharya Response')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final state = context.read<AstrologerState>();
              Navigator.of(dlg).pop();
              await state.answerAdminQuestion((q['id'] as num).toInt(), ansCtrl.text.trim());
            },
            child: const Text('Submit Answer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final canContent = state.hasPermission('content.manage');
    final canSupport = state.hasPermission('support.manage');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (canContent)
              ElevatedButton.icon(
                onPressed: () => _openNewBlogDialog(context),
                icon: const Icon(Icons.post_add_rounded, size: 17),
                label: const Text('Publish Blog'),
              ),
            if (canSupport)
              OutlinedButton.icon(
                onPressed: () => _openBroadcastDialog(context),
                icon: const Icon(Icons.campaign_outlined, size: 17),
                label: const Text('Broadcast Alert'),
              ),
          ],
        ),
        if (canSupport) ...[
          const SizedBox(height: 16),
          const Text('Seeker Q&A & Support Tickets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          ...state.adminQuestions.map((q) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${q['category']} • ${q['status']}', style: const TextStyle(fontSize: 11.5, color: AppColors.primaryOrange, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text((q['question'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => _openAnswerDialog(context, q),
                      child: const Text('Answer Question'),
                    ),
                  ],
                ),
              )),
          ...state.adminTickets.map((t) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${t['ticket_code']} • ${t['subject']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text((t['message'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => state.updateAdminTicket((t['id'] as num).toInt(), 'Resolved'),
                      child: Text(t['status'] == 'Resolved' ? 'Resolved' : 'Resolve'),
                    ),
                  ],
                ),
              )),
        ],
        if (canContent) ...[
          const SizedBox(height: 16),
          const Text('Blogs & Astromall Catalog', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          ...state.adminBlogs.map((b) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text('${b['title']} (${b['category']})', style: const TextStyle(fontWeight: FontWeight.w700)),
              )),
        ],
      ],
    );
  }
}

class _AdminRolesView extends StatefulWidget {
  const _AdminRolesView();

  @override
  State<_AdminRolesView> createState() => _AdminRolesViewState();
}

class _AdminRolesViewState extends State<_AdminRolesView> {
  int _subTab = 0;

  void _openRoleEditor(BuildContext context, {RoleDef? existing}) {
    final state = context.read<AstrologerState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final selectedPerms = (existing?.permissions.map((p) => p.slug).toSet()) ??
        <String>{'admin.dashboard.view'};

    showDialog(
      context: context,
      builder: (dlg) => StatefulBuilder(
        builder: (_, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Create Custom Role' : 'Edit ${existing.name}'),
          content: SizedBox(
            width: 340,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Role Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Permissions', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  ...state.adminAllPermissions.map((p) {
                    final checked = selectedPerms.contains(p.slug);
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(p.slug, style: const TextStyle(fontSize: 11)),
                      value: checked,
                      activeColor: AppColors.primaryOrange,
                      onChanged: (val) {
                        setLocal(() {
                          if (val == true) {
                            selectedPerms.add(p.slug);
                          } else {
                            selectedPerms.remove(p.slug);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().length < 2 || selectedPerms.isEmpty) return;
                Navigator.of(dlg).pop();
                if (existing == null) {
                  await state.createAdminRole(
                    nameCtrl.text.trim(),
                    descCtrl.text.trim(),
                    selectedPerms.toList(),
                  );
                } else {
                  await state.updateAdminRole(
                    existing.id,
                    nameCtrl.text.trim(),
                    descCtrl.text.trim(),
                    selectedPerms.toList(),
                  );
                }
              },
              child: Text(existing == null ? 'Create Role' : 'Save Role'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAssignUserRoles(BuildContext context, AdminUserEntry user) {
    final state = context.read<AstrologerState>();
    final selectedRoles = user.rbacRoleSlugs.toSet();
    final directAllows = <String>{};

    showDialog(
      context: context,
      builder: (dlg) => StatefulBuilder(
        builder: (_, setLocal) => AlertDialog(
          title: Text('Assign Roles • ${user.name}'),
          content: SizedBox(
            width: 340,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('RBAC Roles', style: TextStyle(fontWeight: FontWeight.w800)),
                  ...state.adminRoles.map((r) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text('${r.permissions.length} permissions', style: const TextStyle(fontSize: 11)),
                        value: selectedRoles.contains(r.slug),
                        activeColor: AppColors.primaryOrange,
                        onChanged: (v) {
                          setLocal(() {
                            if (v == true) {
                              selectedRoles.add(r.slug);
                            } else {
                              selectedRoles.remove(r.slug);
                            }
                          });
                        },
                      )),
                  const Divider(),
                  const Text('Extra Permission Grants', style: TextStyle(fontWeight: FontWeight.w800)),
                  ...state.adminAllPermissions.map((p) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.name, style: const TextStyle(fontSize: 12.5)),
                        value: directAllows.contains(p.slug),
                        activeColor: AppColors.primaryOrange,
                        onChanged: (v) {
                          setLocal(() {
                            if (v == true) {
                              directAllows.add(p.slug);
                            } else {
                              directAllows.remove(p.slug);
                            }
                          });
                        },
                      )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dlg).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(dlg).pop();
                final msg = await state.assignAdminUserRoles(
                  user.id,
                  selectedRoles.toList(),
                  directAllows.toList(),
                );
                if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
              },
              child: const Text('Save Access'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Roles'),
              selected: _subTab == 0,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(color: _subTab == 0 ? Colors.white : AppColors.textPrimary),
              onSelected: (_) => setState(() => _subTab = 0),
            ),
            ChoiceChip(
              label: const Text('Staff & Users'),
              selected: _subTab == 1,
              selectedColor: AppColors.primaryOrange,
              labelStyle: TextStyle(color: _subTab == 1 ? Colors.white : AppColors.textPrimary),
              onSelected: (_) => setState(() => _subTab = 1),
            ),
            ElevatedButton.icon(
              onPressed: () => _openRoleEditor(context),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Role'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_subTab == 0)
          ...state.adminRoles.map((role) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            role.name,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                          ),
                        ),
                        _StatusChip('${role.usersCount} user(s)'),
                        if (role.slug != 'super_admin') ...[
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () => _openRoleEditor(context, existing: role),
                            icon: const Icon(Icons.edit_outlined, size: 19, color: AppColors.primaryOrange),
                          ),
                        ],
                      ],
                    ),
                    if (role.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(role.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: role.permissions
                          .map((p) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.lightOrange,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  p.slug,
                                  style: const TextStyle(
                                    color: AppColors.deepOrange,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ))
        else
          ...state.adminUsers.map((u) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            'Roles: ${u.rbacRoleNames.isNotEmpty ? u.rbacRoleNames.join(', ') : u.role} • ${u.effectivePermissions.length} perms',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _openAssignUserRoles(context, u),
                      child: const Text('Assign'),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}

class _AdminStatTile extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _AdminStatTile(this.width, this.label, this.value, this.icon, this.color);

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
                radius: 15,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String text;

  const _StatusChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.deepOrange,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/screens/admin_screens.dart';
import 'package:swami_astro_acharya/screens/consultation_screens.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

Future<void> openSessionScreen(BuildContext context, ConsultationSession session) {
  if (session.mode == 'call') {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AstrologerAudioCallScreen(initialSession: session)),
    );
  }
  if (session.mode == 'video') {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AstrologerVideoCallScreen(initialSession: session)),
    );
  }
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AstrologerChatScreen(initialSession: session)),
  );
}

class ConsultationsTab extends StatefulWidget {
  final String initialFilter;

  const ConsultationsTab({super.key, this.initialFilter = 'All'});

  @override
  State<ConsultationsTab> createState() => _ConsultationsTabState();
}

class _ConsultationsTabState extends State<ConsultationsTab> {
  late String _filter;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  void didUpdateWidget(covariant ConsultationsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _filter = widget.initialFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final items = state.consultations.where((c) {
      if (_filter == 'Incoming' && !c.isRinging) return false;
      if (_filter == 'Audio' && c.mode != 'call') return false;
      if (_filter == 'Video' && c.mode != 'video') return false;
      if (_filter == 'Chat' && c.mode != 'chat') return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        final cname = (c.customer?.name ?? '').toLowerCase();
        if (!cname.contains(q) && !c.mode.toLowerCase().contains(q)) return false;
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primaryOrange,
        onRefresh: state.loadPortalData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _PortalTopHeader(
              title: 'Consultations',
              subtitle: 'Real-time call, video & live chat requests',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${items.length} sessions',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _search = v.trim()),
            decoration: const InputDecoration(
              hintText: 'Search by customer name or consultation type...',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['All', 'Incoming', 'Chat', 'Audio', 'Video'].map((f) {
                final active = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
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
          const SizedBox(height: 14),
          if (items.isEmpty)
            _EmptyStateBox(
              icon: Icons.support_agent_rounded,
              title: 'No consultations in $_filter',
              subtitle: 'Incoming audio, video & chat consultations appear here automatically.',
            )
          else
            ...items.map((session) {
              final cname = session.customer?.name ?? 'Customer #${session.userId}';
              final net = state.profile?.netFromGross(session.cost) ?? ((session.cost * 75) ~/ 100);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: session.isRinging ? AppColors.primaryOrange : AppColors.border,
                    width: session.isRinging ? 1.6 : 1,
                  ),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.lightOrange,
                          child: Text(
                            cname.isNotEmpty ? cname[0].toUpperCase() : 'C',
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
                                cname,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session.mode.toUpperCase()} • ${session.durationMins} mins • Rate ₹${session.ratePerMin}/min',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: session.isRinging
                                ? AppColors.warningSoft
                                : (session.status == 'Completed'
                                    ? AppColors.successSoft
                                    : AppColors.lightOrange),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            session.isRinging ? 'Ringing' : session.status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: session.isRinging
                                  ? AppColors.deepOrange
                                  : (session.status == 'Completed'
                                      ? AppColors.success
                                      : AppColors.primaryOrange),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (session.lastMessage.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        session.lastMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Net Share: ₹$net',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (session.isRinging) ...[
                          TextButton(
                            onPressed: () => state.rejectConsultation(session.id),
                            child: const Text(
                              'Reject',
                              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final accepted = await state.acceptConsultation(session.id);
                              if (context.mounted && accepted != null) {
                                await openSessionScreen(context, accepted);
                              }
                            },
                            icon: const Icon(Icons.call_rounded, size: 17),
                            label: const Text('Accept'),
                          ),
                        ] else
                          OutlinedButton.icon(
                            onPressed: () => openSessionScreen(context, session),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryOrange,
                              side: const BorderSide(color: AppColors.primaryOrange),
                            ),
                            icon: Icon(
                              session.mode == 'video'
                                  ? Icons.videocam_outlined
                                  : (session.mode == 'call'
                                      ? Icons.call_outlined
                                      : Icons.chat_bubble_outline),
                              size: 17,
                            ),
                            label: Text(session.isActive ? 'Open Live' : 'View Session'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
      ),
    );
  }
}

class CustomersTab extends StatefulWidget {
  const CustomersTab({super.key});

  @override
  State<CustomersTab> createState() => _CustomersTabState();
}

class _CustomersTabState extends State<CustomersTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final list = state.customers.where((c) {
      if (_query.isEmpty) return true;
      return c.name.toLowerCase().contains(_query.toLowerCase()) ||
          c.pob.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primaryOrange,
        onRefresh: state.loadPortalData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const _PortalTopHeader(
              title: 'Customers & Charts',
              subtitle: 'Authorized seeker birth details, history & reviews.',
            ),
            const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: const InputDecoration(
              hintText: 'Search customer name or birth city...',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const _EmptyStateBox(
              icon: Icons.people_outline_rounded,
              title: 'No customer records yet',
              subtitle: 'Once seekers consult you, their authorized profiles appear here.',
            )
          else
            ...list.map((cust) {
              return InkWell(
                onTap: () => _showCustomerDetail(context, cust),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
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
                            radius: 22,
                            backgroundColor: AppColors.lightOrange,
                            child: Text(
                              cust.name.isNotEmpty ? cust.name[0].toUpperCase() : 'S',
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
                                  cust.name,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${cust.pob} • ${cust.rashiId.toUpperCase()}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${cust.netEarned}',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${cust.totalMinutes} mins',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _SmallTag('Chat: ${cust.chatCount}'),
                          _SmallTag('Audio: ${cust.callCount}'),
                          _SmallTag('Video: ${cust.videoCount}'),
                          if (cust.review != null)
                            _SmallTag('★ ${cust.review!['rating']} Review'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
      ),
    );
  }

  void _showCustomerDetail(BuildContext context, CustomerDirectoryEntry cust) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              cust.name,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Gender: ${cust.gender} • DOB: ${cust.dob} • TOB: ${cust.tob}\nBirth Place: ${cust.pob} • Rashi: ${cust.rashiId.toUpperCase()}',
              style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
            ),
            if (cust.review != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightOrange,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer Review • ★ ${cust.review!['rating']}/5',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepOrange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text((cust.review!['comment'] ?? '').toString()),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Consultation History',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...cust.history.map((h) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${(h['mode'] ?? '').toString().toUpperCase()} • ${h['status']}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Text(
                          '${h['duration_mins']} min • Net ₹${h['net_earned']}',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (h['last_message'] ?? '').toString(),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class EarningsTab extends StatefulWidget {
  const EarningsTab({super.key});

  @override
  State<EarningsTab> createState() => _EarningsTabState();
}

class _EarningsTabState extends State<EarningsTab> {
  int _tabIndex = 0;

  void _openWithdrawDialog(BuildContext context, int available) {
    final amountCtrl = TextEditingController(text: available > 0 ? '$available' : '');
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Request Bank Withdrawal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available payout balance: ₹$available'),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Withdrawal Amount (Min ₹100)',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
              final state = this.context.read<AstrologerState>();
              final messenger = ScaffoldMessenger.of(this.context);
              Navigator.of(dialogCtx).pop();
              if (amt < 100) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Minimum withdrawal amount is ₹100.')),
                );
                return;
              }
              final msg = await state.requestPayout(amt);
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text(msg ?? state.lastError ?? 'Withdrawal failed.')),
              );
            },
            child: const Text('Submit Payout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final e = state.earnings;
    final astro = state.profile;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primaryOrange,
        onRefresh: state.loadPortalData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _PortalTopHeader(
              title: 'Earnings & Payouts',
              subtitle: 'Commission breakdown & bank withdrawals',
              trailing: TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AnalyticsReportScreen()),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 17),
                label: const Text(
                  'Analytics',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.brandGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Payout Balance',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '₹${e.availablePayoutBalance}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: e.availablePayoutBalance >= 100
                          ? () => _openWithdrawDialog(context, e.availablePayoutBalance)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryOrange,
                        disabledBackgroundColor: Colors.white.withValues(alpha: 0.5),
                      ),
                      child: const Text('Withdraw'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Commission Rate: ${e.commissionRate}% platform fee • Pending Settlement: ₹${e.pendingSettlement}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricTile('Today', '₹${e.todayEarnings}'),
              _MetricTile('Weekly', '₹${e.weeklyEarnings}'),
              _MetricTile('Monthly', '₹${e.monthlyEarnings}'),
              _MetricTile('Total Net', '₹${e.totalNetEarnings}'),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.lightOrange,
                  child: Icon(Icons.account_balance_rounded, color: AppColors.primaryOrange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Settlement Bank Account',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (astro?.bankAccountNumber?.isNotEmpty ?? false)
                            ? '${astro!.bankAccountName ?? astro.name} • ••••${astro.bankAccountNumber!.length > 4 ? astro.bankAccountNumber!.substring(astro.bankAccountNumber!.length - 4) : astro.bankAccountNumber} (${astro.bankIfsc ?? ''})'
                            : 'No bank account added yet',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Payout History')),
                  selected: _tabIndex == 0,
                  selectedColor: AppColors.primaryOrange,
                  labelStyle: TextStyle(
                    color: _tabIndex == 0 ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _tabIndex = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Session Earnings')),
                  selected: _tabIndex == 1,
                  selectedColor: AppColors.primaryOrange,
                  labelStyle: TextStyle(
                    color: _tabIndex == 1 ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _tabIndex = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_tabIndex == 0)
            if (e.payouts.isEmpty)
              const _EmptyStateBox(
                icon: Icons.payments_outlined,
                title: 'No payouts requested yet',
                subtitle: 'Your withdrawal transactions appear here once submitted.',
              )
            else
              ...e.payouts.map((p) => Container(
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
                              Text(
                                p.payoutCode,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.bankSummary,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${p.netAmount}',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              p.status,
                              style: const TextStyle(
                                color: AppColors.primaryOrange,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ))
          else if (e.consultationLedger.isEmpty)
            const _EmptyStateBox(
              icon: Icons.receipt_long_outlined,
              title: 'No settled sessions yet',
              subtitle: 'Completed consultations display gross, commission & net breakdown here.',
            )
          else
            ...e.consultationLedger.map((item) => Container(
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
                            Text(
                              '${item['customer_name']} • ${(item['mode'] ?? '').toString().toUpperCase()}',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item['duration_mins']} min • Gross ₹${item['gross_amount']} (-₹${item['commission_amount']} fee)',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+₹${item['net_amount']}',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
      ),
    );
  }
}

class AnalyticsReportScreen extends StatelessWidget {
  const AnalyticsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final overview = (state.analytics['overview'] as Map<String, dynamic>?) ?? {};
    final modes = List<Map<String, dynamic>>.from(state.analytics['mode_breakdown'] ?? const []);
    final cancels = (state.analytics['cancellations'] as Map<String, dynamic>?) ?? {};
    final ratings = List<Map<String, dynamic>>.from(state.analytics['rating_distribution'] ?? const []);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricTile('Daily Net', '₹${overview['today_net'] ?? 0}'),
              _MetricTile('Weekly Net', '₹${overview['weekly_net'] ?? 0}'),
              _MetricTile('Monthly Net', '₹${overview['monthly_net'] ?? 0}'),
              _MetricTile('Avg Rating', '★ ${overview['average_rating'] ?? 5.0}'),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Audio, Video & Chat Breakdown',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...modes.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      m['mode'] == 'video'
                          ? Icons.videocam_rounded
                          : (m['mode'] == 'call' ? Icons.call_rounded : Icons.chat_rounded),
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(m['mode'] ?? '').toString().toUpperCase()} Consultations',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${m['count'] ?? 0} sessions • ${m['minutes'] ?? 0} total mins',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${m['net_earnings'] ?? 0}',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          const Text(
            'Cancellation & Timeout Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _KeyValRow('Rejected Calls', '${cancels['rejected'] ?? 0}'),
                _KeyValRow('Missed / Timed Out', '${cancels['missed'] ?? 0}'),
                _KeyValRow('Ended by Low Balance', '${cancels['insufficient_balance'] ?? 0}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Customer Ratings Distribution',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: ratings
                  .map((r) => _KeyValRow('${r['stars']} Stars', '${r['count']} reviews'))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileSettingsTab extends StatelessWidget {
  const ProfileSettingsTab({super.key});

  void _openEditProfileSheet(BuildContext context, AcharyaProfile astro) {
    final nameCtrl = TextEditingController(text: astro.name);
    final cityCtrl = TextEditingController(text: astro.city);
    final expCtrl = TextEditingController(text: '${astro.experienceYears}');
    final bioCtrl = TextEditingController(text: astro.bio);
    final chatCtrl = TextEditingController(text: '${astro.chatRate}');
    final callCtrl = TextEditingController(text: '${astro.callRate}');
    final videoCtrl = TextEditingController(text: '${astro.videoRate}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Acharya Profile & Rates',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 10),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City')),
              const SizedBox(height: 10),
              TextField(
                controller: expCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Experience (Years)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: chatCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Chat ₹/m'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: callCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Call ₹/m'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: videoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Video ₹/m'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PrimaryGradientButton(
                label: 'Save Profile',
                onPressed: () async {
                  Navigator.of(sheetCtx).pop();
                  await context.read<AstrologerState>().updateProfile({
                    'name': nameCtrl.text.trim(),
                    'city': cityCtrl.text.trim(),
                    'experience_years': int.tryParse(expCtrl.text.trim()) ?? astro.experienceYears,
                    'bio': bioCtrl.text.trim(),
                    'price_per_min': int.tryParse(chatCtrl.text.trim()) ?? astro.chatRate,
                    'call_rate_per_minute': int.tryParse(callCtrl.text.trim()) ?? astro.callRate,
                    'video_price_per_min': int.tryParse(videoCtrl.text.trim()) ?? astro.videoRate,
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openBankSheet(BuildContext context, AcharyaProfile astro) {
    final holderCtrl = TextEditingController(text: astro.bankAccountName ?? '');
    final accCtrl = TextEditingController(text: astro.bankAccountNumber ?? '');
    final ifscCtrl = TextEditingController(text: astro.bankIfsc ?? '');
    final panCtrl = TextEditingController(text: astro.panNumber ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Bank & PAN Settlement Details',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: holderCtrl,
                decoration: const InputDecoration(labelText: 'Account Holder Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: accCtrl,
                decoration: const InputDecoration(labelText: 'Account Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ifscCtrl,
                decoration: const InputDecoration(labelText: 'IFSC Code'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: panCtrl,
                decoration: const InputDecoration(labelText: 'PAN Number'),
              ),
              const SizedBox(height: 16),
              PrimaryGradientButton(
                label: 'Update Bank Details',
                onPressed: () async {
                  Navigator.of(sheetCtx).pop();
                  await context.read<AstrologerState>().updateProfile({
                    'bank_account_name': holderCtrl.text.trim(),
                    'bank_account_number': accCtrl.text.trim(),
                    'bank_ifsc': ifscCtrl.text.trim().toUpperCase(),
                    'pan_number': panCtrl.text.trim().toUpperCase(),
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final astro = state.profile;
    if (astro == null) return const SizedBox.shrink();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const _PortalTopHeader(
            title: 'Acharya Profile',
            subtitle: 'Pricing, KYC documents, bank details & alerts',
          ),
          const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              AstroAvatarImage(avatarUrl: astro.avatarUrl, name: astro.name, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            astro.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (astro.verified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, color: AppColors.primaryOrange, size: 18),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${astro.specializations.join(' • ')} • ${astro.experienceYears} yrs',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Chat ₹${astro.chatRate}/m • Audio ₹${astro.callRate}/m • Video ₹${astro.videoRate}/m',
                      style: const TextStyle(
                        color: AppColors.primaryOrange,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (state.hasAnyAdminAccess)
          _ProfileActionTile(
            icon: Icons.admin_panel_settings_rounded,
            title: 'Admin Control Center (RBAC)',
            subtitle: '${state.permissions.length} permission(s) • Roles: ${state.roles.join(', ')}',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminControlCenter(embedded: false)),
            ),
          ),
        _ProfileActionTile(
          icon: Icons.edit_outlined,
          title: 'Edit Profile, Experience & Consultation Pricing',
          subtitle: '${astro.city} • ${astro.languages.join(', ')}',
          onTap: () => _openEditProfileSheet(context, astro),
        ),
        _ProfileActionTile(
          icon: Icons.account_balance_outlined,
          title: 'Bank Account & PAN Details',
          subtitle: 'IFSC: ${astro.bankIfsc ?? 'Not set'} • PAN: ${astro.panNumber ?? 'Not set'}',
          onTap: () => _openBankSheet(context, astro),
        ),
        _ProfileActionTile(
          icon: Icons.verified_user_outlined,
          title: 'Verification Documents',
          subtitle: 'Gov ID: ${astro.govIdNumber ?? 'Verified'} • Status: ${astro.verificationStatus.toUpperCase()}',
          onTap: () => _showInfoDialog(
            context,
            'KYC Verification Status',
            'Status: ${astro.verificationStatus.toUpperCase()}\nGov ID: ${astro.govIdNumber ?? 'On file'}\nPAN: ${astro.panNumber ?? 'On file'}\n${astro.verificationNote ?? ''}',
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
                value: astro.pushNotifications,
                activeThumbColor: AppColors.primaryOrange,
                onChanged: (v) => state.updateProfile({'push_notifications': v}),
              ),
              const Divider(height: 1, color: AppColors.border),
              SwitchListTile(
                title: const Text('Incoming Call Alerts', style: TextStyle(fontWeight: FontWeight.w700)),
                value: astro.callAlerts,
                activeThumbColor: AppColors.primaryOrange,
                onChanged: (v) => state.updateProfile({'call_alerts': v}),
              ),
              const Divider(height: 1, color: AppColors.border),
              SwitchListTile(
                title: const Text('Incoming Chat Alerts', style: TextStyle(fontWeight: FontWeight.w700)),
                value: astro.chatAlerts,
                activeThumbColor: AppColors.primaryOrange,
                onChanged: (v) => state.updateProfile({'chat_alerts': v}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.translate_rounded, color: AppColors.primaryOrange),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('App Language', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.selectedLanguage,
                  items: const ['English', 'Hindi', 'Sanskrit', 'Marathi']
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) state.setLanguage(v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _ProfileActionTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy Policy & Terms',
          subtitle: 'Swami Astro Acharya Partner Agreement & Confidentiality',
          onTap: () => _showInfoDialog(
            context,
            'Privacy Policy & Terms',
            'All customer birth details, chat transcripts, and audio/video sessions are encrypted and strictly confidential under Swami Astro Partner Guidelines.',
          ),
        ),
        _ProfileActionTile(
          icon: Icons.support_agent_outlined,
          title: 'Acharya Partner Support',
          subtitle: 'partner-support@swamiastro.in • Settlement & Technical Desk',
          onTap: () => _showInfoDialog(
            context,
            'Acharya Partner Support',
            'Contact partner-support@swamiastro.in or call our Acharya Desk between 8 AM and 10 PM IST for settlement or KYC queries.',
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: state.logout,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          child: Icon(icon, color: AppColors.primaryOrange, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        onTap: onTap,
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;

  const _MetricTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 44) / 2;
    return Container(
      width: width.clamp(140, 260),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _SmallTag extends StatelessWidget {
  final String text;

  const _SmallTag(this.text);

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
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _KeyValRow extends StatelessWidget {
  final String k;
  final String v;

  const _KeyValRow(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryOrange)),
        ],
      ),
    );
  }
}

class _EmptyStateBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyStateBox({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppColors.primaryOrange),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _PortalTopHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _PortalTopHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -18,
            top: -22,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.16,
                child: Image.asset(
                  'assets/images/auth/02-zodiac-wheel.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Row(
            children: [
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

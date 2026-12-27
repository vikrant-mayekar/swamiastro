import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/data/seed_data.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';

class AstrologerProfileScreen extends StatelessWidget {
  final Astrologer astrologer;
  const AstrologerProfileScreen({super.key, required this.astrologer});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final saved = state.savedAstrologerIds.contains(astrologer.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Astrologer Profile'),
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? state.palette.primary : null),
            onPressed: () => state.toggleSaveAstrologer(astrologer.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    AstrologerAvatar(config: astrologer.avatarConfig, size: 72, online: astrologer.online),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(astrologer.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          Text(astrologer.credentials, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                          const SizedBox(height: 6),
                          StatusBadge(label: '${astrologer.statusText} • ${astrologer.nextAvailable}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('${astrologer.rating} ★\n${astrologer.reviewsCount} reviews', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${astrologer.experienceYears}+ yrs\nExperience', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('₹${astrologer.pricePerMin}/m Chat\n₹${astrologer.callPricePerMin}/m Call', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('About Acharya', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                Text(astrologer.bio),
                const SizedBox(height: 10),
                Text('Languages: ${astrologer.languages.join(' • ')}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookAppointmentScreen(astrologer: astrologer))),
            icon: const Icon(Icons.calendar_today_outlined),
            label: const Text('Book Consultation Slot'),
          ),
          const SizedBox(height: 12),
          ...astrologer.reviews.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text(r.author, style: const TextStyle(fontWeight: FontWeight.w700)), StatusBadge(label: '${r.rating}.0 ★ • ${r.tag}')],
                    ),
                    const SizedBox(height: 6),
                    Text(r.comment),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ConsultationScreen(astrologer: astrologer, mode: 'chat'))),
                child: const Text('Chat'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ConsultationScreen(astrologer: astrologer, mode: 'call'))),
                child: const Text('Call'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookAppointmentScreen extends StatefulWidget {
  final Astrologer astrologer;
  const BookAppointmentScreen({super.key, required this.astrologer});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  String _mode = 'Video';
  String _slot = '06:30 PM';
  int _duration = 15;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rate = _mode == 'Video' ? widget.astrologer.videoPricePerMin : widget.astrologer.pricePerMin;
    final total = rate * _duration;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) ErrorBanner(message: _error!, onRetry: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()))),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.astrologer.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                const Text('Mode', style: TextStyle(fontWeight: FontWeight.w700)),
                Wrap(
                  spacing: 8,
                  children: ['Video', 'Call', 'Chat'].map((m) => ChoiceChip(label: Text(m), selected: _mode == m, onSelected: (_) => setState(() => _mode = m))).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Duration', style: TextStyle(fontWeight: FontWeight.w700)),
                Wrap(
                  spacing: 8,
                  children: [15, 30, 45].map((d) => ChoiceChip(label: Text('$d mins'), selected: _duration == d, onSelected: (_) => setState(() => _duration = d))).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Time Slot', style: TextStyle(fontWeight: FontWeight.w700)),
                Wrap(
                  spacing: 8,
                  children: ['10:00 AM', '04:00 PM', '06:30 PM'].map((s) => ChoiceChip(label: Text(s), selected: _slot == s, onSelected: (_) => setState(() => _slot = s))).toList(),
                ),
                const SizedBox(height: 16),
                Text('Total: ₹$total (Wallet: ₹${state.user.walletBalance})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final rec = await state.bookAppointment(
                      astro: widget.astrologer,
                      mode: _mode,
                      date: '29 Dec 2026',
                      slot: _slot,
                      durationMins: _duration,
                    );
                    if (!context.mounted) return;
                    if (rec == null) {
                      setState(() => _error = 'Insufficient wallet balance. Need ₹$total.');
                      return;
                    }
                    showAppToast(context, 'Booking ${rec.bookingCode} confirmed!');
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BookingHistoryScreen()));
                  },
                  child: Text('Pay ₹$total & Confirm Slot'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConsultationScreen extends StatefulWidget {
  final Astrologer astrologer;
  final String mode;
  const ConsultationScreen({super.key, required this.astrologer, required this.mode});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final _msgCtrl = TextEditingController();
  final List<Map<String, String>> _messages = [];
  Timer? _timer;
  int _seconds = 0;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _messages.add({
      'sender': 'astro',
      'text': 'Namaste! I have opened your birth chart. What question is on your mind today?',
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_ended) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _endSession() {
    final state = context.read<AppState>();
    final rate = widget.mode == 'video' ? widget.astrologer.videoPricePerMin : widget.astrologer.pricePerMin;
    final mins = (_seconds / 60).ceil().clamp(1, 60);
    final cost = (mins * rate).clamp(0, state.user.walletBalance);
    if (cost > 0) {
      state.deductWallet(cost, '${widget.mode.toUpperCase()} • ${widget.astrologer.name}', '$mins min @ ₹$rate/min');
    }
    state.recordConsultation(
      ConsultationRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        astrologerId: widget.astrologer.id,
        astrologerName: widget.astrologer.name,
        mode: widget.mode,
        durationMins: mins,
        cost: cost,
        status: 'Completed',
        lastMessage: _messages.last['text'] ?? 'Session completed',
        messages: _messages,
      ),
    );
    setState(() => _ended = true);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rate = widget.mode == 'video' ? widget.astrologer.videoPricePerMin : widget.astrologer.pricePerMin;
    if (state.user.walletBalance < rate && !_ended) {
      return Scaffold(
        appBar: AppBar(title: const Text('Insufficient Balance')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 54, color: AppColors.primary),
                const SizedBox(height: 12),
                Text('Minimum ₹$rate needed to start ${widget.mode}.', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  child: const Text('Recharge Wallet'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_ended) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session Summary')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 68, color: AppColors.success),
                const SizedBox(height: 12),
                const Text('Session Completed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReviewsScreen())),
                  child: const Text('Rate & Review Experience'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final timeLabel = '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.astrologer.name} • $timeLabel'),
        actions: [
          TextButton(
            onPressed: _endSession,
            child: const Text('End', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: widget.mode == 'chat'
          ? Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (ctx, i) {
                      final m = _messages[i];
                      final isUser = m['sender'] == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser ? state.palette.primary : AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: isUser ? null : Border.all(color: AppColors.border),
                          ),
                          child: Text(m['text']!, style: TextStyle(color: isUser ? Colors.white : AppColors.primaryText)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'Write a reply...')),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          if (_msgCtrl.text.trim().isEmpty) return;
                          final t = _msgCtrl.text.trim();
                          _msgCtrl.clear();
                          setState(() {
                            _messages.add({'sender': 'user', 'text': t});
                            _messages.add({'sender': 'astro', 'text': 'Your Lagna & Dasha look encouraging for steady progress this quarter.'});
                          });
                        },
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AstrologerAvatar(config: widget.astrologer.avatarConfig, size: 108, online: true),
                  const SizedBox(height: 16),
                  Text(widget.astrologer.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  Text('$timeLabel • ₹$rate/min', style: const TextStyle(color: AppColors.secondaryText)),
                  const SizedBox(height: 36),
                  FloatingActionButton(
                    backgroundColor: AppColors.error,
                    onPressed: _endSession,
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                ],
              ),
            ),
    );
  }
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int _selectedAmt = 500;
  int _selectedBonus = 75;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final palette = state.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Money to Wallet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            color: palette.light,
            borderColor: palette.softBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AVAILABLE BALANCE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: palette.deep)),
                const SizedBox(height: 4),
                Text('₹ ${state.user.walletBalance}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.1,
            ),
            itemCount: SeedData.walletPacks.length,
            itemBuilder: (ctx, i) {
              final p = SeedData.walletPacks[i];
              final amt = p['amount']!;
              final extra = p['extra']!;
              final bonus = p['bonus']!;
              final active = _selectedAmt == amt;

              return InkWell(
                onTap: () => setState(() {
                  _selectedAmt = amt;
                  _selectedBonus = bonus;
                }),
                child: Container(
                  decoration: BoxDecoration(
                    color: active ? palette.light : AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: active ? palette.primary : AppColors.border, width: 1.4),
                  ),
                  child: Stack(
                    children: [
                      if (extra > 0)
                        Positioned(
                          top: 4,
                          right: 6,
                          child: StatusBadge(label: '$extra% Extra'),
                        ),
                      Center(
                        child: Text('₹ $amt', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: active ? palette.deep : AppColors.primaryText)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PaymentGatewayScreen(amount: _selectedAmt, bonus: _selectedBonus)),
            ),
            child: Text('Proceed to Pay ₹$_selectedAmt'),
          ),
          const SectionHeader(title: 'Transaction History'),
          ...state.transactions.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(t.subtitle, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${t.type == 'credit' ? '+' : '-'}₹${t.amount}', style: TextStyle(fontWeight: FontWeight.w700, color: t.status == 'Failed' ? AppColors.error : t.type == 'credit' ? AppColors.success : AppColors.primaryText)),
                        StatusBadge(label: t.status),
                      ],
                    ),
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

class PaymentGatewayScreen extends StatelessWidget {
  final int amount;
  final int bonus;
  const PaymentGatewayScreen({super.key, required this.amount, required this.bonus});

  Future<void> _pay(BuildContext context, String method, {bool fail = false}) async {
    final res = await context.read<AppState>().rechargeWallet(
          amount: amount,
          bonus: bonus,
          method: method,
          simulateFailure: fail,
        );
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PaymentResultScreen(result: res)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Payable', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('₹$amount', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _pay(context, 'Google Pay UPI'),
            icon: const Icon(Icons.payment),
            label: Text('Pay ₹$amount via Google Pay UPI'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _pay(context, 'Debit / Credit Card'),
            icon: const Icon(Icons.credit_card),
            label: Text('Pay ₹$amount via Card'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _pay(context, 'UPI Checkout', fail: true),
            child: const Text('Simulate Payment Failure State', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class PaymentResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const PaymentResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final success = result['success'] == true;
    return Scaffold(
      appBar: AppBar(title: Text(success ? 'Payment Successful!' : 'Payment Failed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(success ? Icons.check_circle : Icons.error, size: 78, color: success ? AppColors.success : AppColors.error),
              const SizedBox(height: 16),
              Text(
                success ? '₹${(result['amount'] as int) + (result['bonus'] as int)} Credited!' : 'Transaction Unsuccessful',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text('Payment ID: ${result['txnId']} • ${result['method']}'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _tab = 'Wallet';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: Column(
        children: [
          Row(
            children: ['Wallet', 'Order', 'Astromall', 'Report'].map((t) {
              final active = _tab == t;
              return Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _tab = t),
                  child: Text(t, style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w500)),
                ),
              );
            }).toList(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_tab == 'Wallet')
                  ...state.transactions.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(child: Text('${t.title} • ₹${t.amount} (${t.status})')),
                      )),
                if (_tab == 'Order')
                  ...state.bookings.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(child: Text('${b.astrologerName} • ${b.date} (${b.status})')),
                      )),
                if (_tab == 'Astromall')
                  if (state.mallOrders.isEmpty)
                    const EmptyState(icon: Icons.shopping_bag_outlined, title: 'No Data Available', description: 'No Astromall orders yet.')
                  else
                    ...state.mallOrders.map((o) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(child: Text('${o.title} • ₹${o.amount} (${o.status})')),
                        )),
                if (_tab == 'Report')
                  ...state.askedQuestions.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(child: Text('${q.category}: ${q.question}')),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Booking History')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.bookings.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final b = state.bookings[i];
          return AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.astrologerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${b.mode} • ${b.date} at ${b.slot}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    StatusBadge(label: b.status),
                    if (b.status == 'Upcoming')
                      TextButton(onPressed: () => state.cancelBooking(b.id), child: const Text('Cancel')),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SavedAstrologersScreen extends StatelessWidget {
  const SavedAstrologersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final saved = state.astrologers.where((a) => state.savedAstrologerIds.contains(a.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Astrologers')),
      body: saved.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: EmptyState(icon: Icons.favorite_border, title: 'No saved astrologers', description: 'Tap the heart icon on any astrologer to save them.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) => AppCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AstrologerProfileScreen(astrologer: saved[i]))),
                child: Text('${saved[i].name} • ₹${saved[i].pricePerMin}/min', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _nameCtrl = TextEditingController(text: context.read<AppState>().user.name);
  late final _emailCtrl = TextEditingController(text: context.read<AppState>().user.email);
  late final _dobCtrl = TextEditingController(text: context.read<AppState>().user.dob);
  late final _tobCtrl = TextEditingController(text: context.read<AppState>().user.tob);
  late final _pobCtrl = TextEditingController(text: context.read<AppState>().user.pob);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Personal Info')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 12),
          TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 12),
          TextField(controller: _dobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth')),
          const SizedBox(height: 12),
          TextField(controller: _tobCtrl, decoration: const InputDecoration(labelText: 'Time of Birth')),
          const SizedBox(height: 12),
          TextField(controller: _pobCtrl, decoration: const InputDecoration(labelText: 'Place of Birth')),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await context.read<AppState>().updateProfile(
                    name: _nameCtrl.text.trim(),
                    email: _emailCtrl.text.trim(),
                    gender: context.read<AppState>().user.gender,
                    dob: _dobCtrl.text.trim(),
                    tob: _tobCtrl.text.trim(),
                    pob: _pobCtrl.text.trim(),
                  );
              if (!context.mounted) return;
              showAppToast(context, 'Profile saved!');
              Navigator.pop(context);
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(onPressed: state.markAllNotificationsRead, child: const Text('Mark read')),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final n = state.notifications[i];
          return AppCard(
            color: n.unread ? state.palette.light : AppColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(n.body, style: const TextStyle(color: AppColors.secondaryText)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  int _rating = 5;
  final _commentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Please Rate the Swami Astro App!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    icon: Icon(i < _rating ? Icons.star : Icons.star_border, color: const Color(0xFFF5B400), size: 34),
                    onPressed: () => setState(() => _rating = i + 1),
                  );
                }),
              ),
              TextField(controller: _commentCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Enter Your Comment')),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () async {
                  await state.submitReview(_rating, _commentCtrl.text.trim());
                  if (!context.mounted) return;
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Submit Successful'),
                      actions: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.pop(context);
                          },
                          child: const Text('Ok'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _subCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Are all Swami Astro astrologers verified?', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Yes, every Acharya passes a 4-stage Jyotish verification.'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                TextField(controller: _subCtrl, decoration: const InputDecoration(labelText: 'Subject')),
                const SizedBox(height: 10),
                TextField(controller: _msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message')),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    if (_subCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) return;
                    await context.read<AppState>().submitSupportTicket(_subCtrl.text.trim(), _msgCtrl.text.trim());
                    if (!context.mounted) return;
                    _subCtrl.clear();
                    _msgCtrl.clear();
                    showAppToast(context, 'Support ticket submitted!');
                  },
                  child: const Text('Submit Ticket'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: AppCard(
          child: Text(
            'Swami Astro keeps your birth details, Kundli charts, and consultation transcripts strictly confidential and encrypted. Payment credentials are never stored on device.',
            style: TextStyle(height: 1.5),
          ),
        ),
      ),
    );
  }
}

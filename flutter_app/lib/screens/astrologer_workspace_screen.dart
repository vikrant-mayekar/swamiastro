import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';

/// Synchronized Astrologer Side Workspace for incoming calls, customer profiles, chat replies & earnings.
class AstrologerWorkspaceScreen extends StatefulWidget {
  const AstrologerWorkspaceScreen({super.key});

  @override
  State<AstrologerWorkspaceScreen> createState() => _AstrologerWorkspaceScreenState();
}

class _AstrologerWorkspaceScreenState extends State<AstrologerWorkspaceScreen> {
  int _selectedAstrologerId = 1;
  int _totalEarnings = 0;
  bool _loading = true;
  List<ConsultationRecord> _queue = [];
  ConsultationRecord? _activeThread;
  final _replyCtrl = TextEditingController();
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadQueue();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _loadQueue(silent: true));
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadQueue({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    final res = await context.read<AppState>().rtc.fetchAstrologerQueue(_selectedAstrologerId);
    if (!mounted) return;

    if (res == null || res['success'] != true) {
      setState(() => _loading = false);
      return;
    }

    final list = (res['consultations'] as List? ?? [])
        .map((e) => ConsultationRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    setState(() {
      _loading = false;
      _totalEarnings = (res['total_earnings'] as num?)?.toInt() ?? 0;
      _queue = list;
      if (_activeThread != null) {
        _activeThread = list.firstWhere(
          (c) => c.id == _activeThread!.id,
          orElse: () => _activeThread!,
        );
      }
    });
  }

  Future<void> _accept(ConsultationRecord con) async {
    final res = await context.read<AppState>().rtc.acceptIncomingCall(con.id);
    if (!mounted) return;
    if (res != null && res['success'] == true) {
      showAppToast(context, 'Accepted ${con.mode.toUpperCase()} consultation');
      await _loadQueue(silent: true);
      setState(() {
        _activeThread = _queue.firstWhere((e) => e.id == con.id, orElse: () => con);
      });
    }
  }

  Future<void> _reject(ConsultationRecord con) async {
    final res = await context.read<AppState>().rtc.rejectIncomingCall(con.id);
    if (!mounted) return;
    if (res != null && res['success'] == true) {
      showAppToast(context, 'Declined incoming request');
      await _loadQueue(silent: true);
    }
  }

  Future<void> _sendAstroReply() async {
    final thread = _activeThread;
    final text = _replyCtrl.text.trim();
    if (thread == null || text.isEmpty) return;
    _replyCtrl.clear();
    final res = await context.read<AppState>().rtc.sendMessage(
          consultationId: thread.id,
          text: text,
          asAstrologer: true,
        );
    if (!mounted) return;
    if (res != null && res['success'] == true) {
      await _loadQueue(silent: true);
    }
  }

  Future<void> _endSession(ConsultationRecord con) async {
    await context.read<AppState>().rtc.endConsultation(
          consultationId: con.id,
          durationMins: con.durationMins.clamp(1, 120),
          asAstrologer: true,
        );
    if (!mounted) return;
    showAppToast(context, 'Consultation closed & settled');
    await _loadQueue(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final astros = state.astrologers;

    return Scaffold(
      backgroundColor: ConsultTokens.background,
      appBar: AppBar(
        backgroundColor: ConsultTokens.primaryOrange,
        foregroundColor: Colors.white,
        title: const Text('Acharya Desk (Live Queue)'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Earnings: ₹$_totalEarnings',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              children: [
                const Text('Operating as:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: astros.any((a) => a.id == _selectedAstrologerId)
                        ? _selectedAstrologerId
                        : (astros.isNotEmpty ? astros.first.id : null),
                    items: astros
                        .map((a) => DropdownMenuItem<int>(
                              value: a.id,
                              child: Text(a.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _selectedAstrologerId = v;
                        _activeThread = null;
                      });
                      _loadQueue();
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: ConsultTokens.primaryOrange))
                : _activeThread != null
                    ? _buildActiveThreadPanel(_activeThread!)
                    : _queue.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20),
                            child: EmptyState(
                              icon: Icons.support_agent_rounded,
                              title: 'No incoming sessions yet',
                              description: 'Start a Chat, Audio, or Video session from a customer account to manage it here live.',
                              actionLabel: 'Refresh Queue',
                              onAction: () => _loadQueue(),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _loadQueue(),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _queue.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final con = _queue[idx];
                                final seeker = con.seekerProfile;
                                final isRinging = con.callState == 'ringing';
                                return AppCard(
                                  onTap: () => setState(() => _activeThread = con),
                                  borderColor: isRinging ? ConsultTokens.primaryOrange : ConsultTokens.border,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              seeker?['name']?.toString() ?? 'Seeker #${con.id}',
                                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                            ),
                                          ),
                                          StatusBadge(
                                            label: '${con.mode.toUpperCase()} • ${con.callState.toUpperCase()}',
                                          ),
                                        ],
                                      ),
                                      if (seeker != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'DOB: ${seeker['dob'] ?? '-'} • POB: ${seeker['pob'] ?? '-'} • Bal: ₹${seeker['wallet_balance'] ?? 0}',
                                          style: const TextStyle(fontSize: 12, color: ConsultTokens.secondaryText),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        'Duration: ${con.durationMins}m • Billed: ₹${con.cost}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ConsultTokens.primaryOrange),
                                      ),
                                      const SizedBox(height: 10),
                                      if (isRinging)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () => _reject(con),
                                                style: OutlinedButton.styleFrom(foregroundColor: ConsultTokens.error),
                                                child: const Text('Reject Call'),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed: () => _accept(con),
                                                style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.success),
                                                child: const Text('Accept Call'),
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () => setState(() => _activeThread = con),
                                                child: const Text('Open Session & Reply'),
                                              ),
                                            ),
                                            if (con.status.toLowerCase() == 'active') ...[
                                              const SizedBox(width: 8),
                                              ElevatedButton(
                                                onPressed: () => _endSession(con),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: ConsultTokens.error,
                                                  minimumSize: const Size(84, 40),
                                                ),
                                                child: const Text('End'),
                                              ),
                                            ],
                                          ],
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveThreadPanel(ConsultationRecord con) {
    final seeker = con.seekerProfile;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: ConsultTokens.softOrange,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _activeThread = null),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seeker?['name']?.toString() ?? 'Customer',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    Text(
                      '${seeker?['gender'] ?? ''} • DOB: ${seeker?['dob'] ?? ''} • ${seeker?['pob'] ?? ''} • Earned ₹${con.cost}',
                      style: const TextStyle(fontSize: 11.5, color: ConsultTokens.secondaryText),
                    ),
                  ],
                ),
              ),
              if (con.callState != 'ended')
                TextButton(
                  onPressed: () => _endSession(con),
                  child: const Text('End', style: TextStyle(color: ConsultTokens.error, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: con.structuredMessages.length,
            itemBuilder: (_, idx) {
              final m = con.structuredMessages[idx];
              final isAstro = m.senderRole == 'astro';
              return Align(
                alignment: isAstro ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: isAstro ? ConsultTokens.primaryOrange : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isAstro ? null : Border.all(color: ConsultTokens.border),
                  ),
                  child: Text(
                    m.body,
                    style: TextStyle(color: isAstro ? Colors.white : ConsultTokens.text),
                  ),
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
                child: TextField(
                  controller: _replyCtrl,
                  decoration: const InputDecoration(hintText: 'Reply as Acharya...'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _sendAstroReply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ConsultTokens.primaryOrange,
                  minimumSize: const Size(82, 46),
                ),
                child: const Text('Send'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

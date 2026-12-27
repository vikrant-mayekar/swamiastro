import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/screens/astrologer_workspace_screen.dart';
import 'package:swami_astro/screens/consultation_call_screens.dart';
import 'package:swami_astro/screens/service_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';
import 'package:swami_astro/widgets/home_dashboard_widgets.dart';

/// Premium Chat List Screen with search, active session indicator, unread badges & Astrologer Desk access.
class ConsultationChatListView extends StatefulWidget {
  final VoidCallback? onExploreAstrologers;

  const ConsultationChatListView({super.key, this.onExploreAstrologers});

  @override
  State<ConsultationChatListView> createState() => _ConsultationChatListViewState();
}

class _ConsultationChatListViewState extends State<ConsultationChatListView> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final topPad = MediaQuery.of(context).padding.top;

    final filtered = state.consultations.where((c) {
      if (_statusFilter == 'Active' && c.status.toLowerCase() != 'active' && c.callState != 'connected') {
        return false;
      }
      if (_statusFilter == 'Completed' && c.status.toLowerCase() != 'completed') {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return c.astrologerName.toLowerCase().contains(q) ||
            c.lastMessage.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final totalUnread = state.consultations.fold<int>(0, (sum, c) => sum + c.unreadCount);

    return ColoredBox(
      color: ConsultTokens.background,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topPad + 12, 16, 16),
            decoration: const BoxDecoration(
              gradient: ConsultTokens.orangeGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Consultations & Chat',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Real-time chat, audio & video sessions',
                            style: TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    if (totalUnread > 0)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '$totalUnread new',
                          style: const TextStyle(
                            color: ConsultTokens.primaryOrange,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AstrologerWorkspaceScreen()),
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.support_agent_rounded, color: Colors.white, size: 15),
                            SizedBox(width: 5),
                            Text(
                              'Acharya Desk',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    style: const TextStyle(fontSize: 13.5, color: ConsultTokens.text),
                    decoration: InputDecoration(
                      filled: false,
                      hintText: 'Search conversations or astrologers...',
                      hintStyle: const TextStyle(fontSize: 13, color: ConsultTokens.secondaryText),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20, color: ConsultTokens.secondaryText),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: ['All', 'Active', 'Completed'].map((tab) {
                final selected = _statusFilter == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _statusFilter = tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: selected ? ConsultTokens.orangeGradient : null,
                        color: selected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected ? Colors.transparent : ConsultTokens.border,
                        ),
                      ),
                      child: Text(
                        tab,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : ConsultTokens.text,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ConsultTokens.primaryOrange,
              onRefresh: () => state.refreshConsultations(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                children: [
                  if (filtered.isEmpty)
                    EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'No conversations found',
                      description: 'Start a private 1-on-1 chat, audio or video session with our verified Acharyas.',
                      actionLabel: 'Find Astrologer',
                      onAction: widget.onExploreAstrologers,
                    )
                  else
                    ...filtered.map((c) {
                      final astro = state.astrologers.firstWhere(
                        (a) => a.id == c.astrologerId,
                        orElse: () => state.astrologers.first,
                      );
                      final isActive = c.status.toLowerCase() == 'active' || c.callState == 'ringing';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            Widget screen;
                            if (c.mode == 'call') {
                              screen = ConsultationAudioCallScreen(
                                astrologer: astro,
                                existingConsultation: c,
                              );
                            } else if (c.mode == 'video') {
                              screen = ConsultationVideoCallScreen(
                                astrologer: astro,
                                existingConsultation: c,
                              );
                            } else {
                              screen = ConsultationChatScreen(
                                astrologer: astro,
                                existingConsultation: c,
                              );
                            }
                            Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ConsultTokens.card,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isActive ? ConsultTokens.primaryOrange.withValues(alpha: 0.45) : ConsultTokens.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: ConsultTokens.primaryOrange.withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    ClipOval(
                                      child: Image.asset(
                                        astrologerStudioPortrait(astro),
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                      ),
                                    ),
                                    Positioned(
                                      right: 1,
                                      bottom: 1,
                                      child: Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: astro.online ? ConsultTokens.success : ConsultTokens.secondaryText,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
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
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    c.astrologerName,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w800,
                                                      color: ConsultTokens.text,
                                                    ),
                                                  ),
                                                ),
                                                if (astro.verified) ...[
                                                  const SizedBox(width: 4),
                                                  const Icon(Icons.verified_rounded, size: 15, color: ConsultTokens.success),
                                                ],
                                              ],
                                            ),
                                          ),
                                          Text(
                                            c.timeLabel,
                                            style: const TextStyle(fontSize: 11, color: ConsultTokens.secondaryText),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          if (isActive)
                                            Container(
                                              margin: const EdgeInsets.only(right: 6),
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: ConsultTokens.success.withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'ACTIVE',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color: ConsultTokens.success,
                                                ),
                                              ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              c.lastMessage.isEmpty ? 'Tap to open consultation' : c.lastMessage,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: ConsultTokens.secondaryText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: ConsultTokens.softOrange,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '${c.mode.toUpperCase()} • ${c.durationMins}m • ₹${c.cost}',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: ConsultTokens.primaryOrange,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          if (c.unreadCount > 0)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: const BoxDecoration(
                                                color: ConsultTokens.primaryOrange,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '${c.unreadCount}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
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
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ConsultTokens.softOrange,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.softOrangeBorder),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Pass Membership',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: ConsultTokens.text),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Priority Astrologer chat every day',
                                style: TextStyle(fontSize: 12, color: ConsultTokens.secondaryText),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembershipScreen())),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ConsultTokens.primaryOrange,
                            minimumSize: const Size(94, 38),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          child: const Text('Buy Now', style: TextStyle(fontSize: 12.5)),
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
    );
  }
}

/// Real-time individual chat consultation screen with billing, media/voice notes, emoji picker & call handoffs.
class ConsultationChatScreen extends StatefulWidget {
  final Astrologer astrologer;
  final ConsultationRecord? existingConsultation;

  const ConsultationChatScreen({
    super.key,
    required this.astrologer,
    this.existingConsultation,
  });

  @override
  State<ConsultationChatScreen> createState() => _ConsultationChatScreenState();
}

class _ConsultationChatScreenState extends State<ConsultationChatScreen> with WidgetsBindingObserver {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final List<ConsultationMessageItem> _messages = [];
  int? _consultationId;
  int _lastSyncedId = 0;
  int _seconds = 0;
  int _billedMins = 0;
  bool _starting = true;
  bool _astroTyping = false;
  bool _showEmojiPicker = false;
  bool _recordingVoice = false;
  int _voiceSecs = 0;
  bool _ended = false;
  bool _disconnected = false;
  bool _insufficientBalance = false;
  String? _errorBanner;
  int? _playingAudioMsgId;

  Timer? _clockTimer;
  Timer? _syncTimer;
  Timer? _voiceTimer;
  Timer? _typingDebounce;

  static const _emojis = [
    '🙏', '✨', '🪐', '🌞', '🌙', '💫', '🔮', '🕉️',
    '❤️', '👍', '🌸', '🪔', '♈', '♉', '♊', '♌',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    _voiceTimer?.cancel();
    _typingDebounce?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_ended && _consultationId != null) {
      _pollSync();
    }
  }

  Future<void> _initSession() async {
    final state = context.read<AppState>();
    if (widget.existingConsultation != null) {
      final ex = widget.existingConsultation!;
      setState(() {
        _consultationId = ex.id;
        _messages.addAll(ex.structuredMessages);
        if (_messages.isNotEmpty) {
          _lastSyncedId = _messages.last.id;
        }
        _ended = ex.status.toLowerCase() == 'completed';
        _starting = false;
      });
      await state.rtc.markRead(ex.id);
      if (!_ended) _startTimers();
      _scrollToBottom();
      return;
    }

    final res = await state.rtc.startSession(
      astrologerId: widget.astrologer.id,
      mode: 'chat',
    );
    if (!mounted) return;

    if (res['success'] != true || res['consultation'] == null) {
      final code = res['code']?.toString();
      setState(() {
        _starting = false;
        _insufficientBalance = code == 'INSUFFICIENT_BALANCE';
        _errorBanner = res['message']?.toString() ?? 'Could not connect chat consultation.';
      });
      return;
    }

    final rec = ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation']));
    state.upsertConsultation(rec);
    setState(() {
      _consultationId = rec.id;
      _messages.addAll(rec.structuredMessages);
      if (_messages.isNotEmpty) {
        _lastSyncedId = _messages.last.id;
      }
      _starting = false;
    });
    _startTimers();
    _scrollToBottom();
  }

  void _startTimers() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _ended) return;
      setState(() => _seconds++);
      if (_seconds == 1 || _seconds % 30 == 0) {
        _tickServerBilling();
      }
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && !_ended && _consultationId != null) {
        _pollSync();
      }
    });
  }

  Future<void> _tickServerBilling() async {
    final id = _consultationId;
    if (id == null || _ended) return;
    final state = context.read<AppState>();
    final res = await state.rtc.tickBilling(consultationId: id, elapsedSecs: _seconds);
    if (!mounted) return;
    if (res == null) {
      setState(() => _disconnected = true);
      return;
    }
    setState(() => _disconnected = false);
    if (res['wallet_balance'] is int) {
      state.setWalletBalance(res['wallet_balance'] as int);
    }
    if (res['billed_mins'] is int) {
      _billedMins = res['billed_mins'] as int;
    }
    if (res['should_end'] == true) {
      setState(() {
        _ended = true;
        _errorBanner = 'Session ended automatically due to insufficient wallet balance.';
      });
      _clockTimer?.cancel();
      _syncTimer?.cancel();
    } else if (res['low_balance'] == true) {
      setState(() {
        _errorBanner = 'Low balance (< 1 min left). Recharge to continue without interruption.';
      });
    }
  }

  Future<void> _pollSync() async {
    final id = _consultationId;
    if (id == null || _ended) return;
    final state = context.read<AppState>();
    final res = await state.rtc.syncSession(
      consultationId: id,
      afterMessageId: _lastSyncedId,
      role: 'user',
    );
    if (!mounted) return;
    if (res == null) {
      setState(() => _disconnected = true);
      return;
    }
    setState(() => _disconnected = false);

    if (res['wallet_balance'] is int) {
      state.setWalletBalance(res['wallet_balance'] as int);
    }

    if (res['consultation'] is Map) {
      final rec = ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation']));
      state.upsertConsultation(rec);
      setState(() => _astroTyping = rec.astroTyping);
      if (rec.callState == 'ended' && !_ended) {
        setState(() {
          _ended = true;
          _errorBanner = 'Consultation ended by ${widget.astrologer.name}.';
        });
        _clockTimer?.cancel();
        _syncTimer?.cancel();
      }
    }

    if (res['new_messages'] is List && (res['new_messages'] as List).isNotEmpty) {
      final incoming = (res['new_messages'] as List)
          .map((e) => ConsultationMessageItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      bool added = false;
      for (final m in incoming) {
        if (!_messages.any((existing) => existing.id == m.id)) {
          _messages.add(m);
          _lastSyncedId = m.id;
          added = true;
        }
      }
      if (added) {
        setState(() {});
        _scrollToBottom();
        await state.rtc.markRead(id);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendTextMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _consultationId == null || _ended) return;
    _msgCtrl.clear();
    await _dispatchMessage(text: text, type: 'text');
  }

  Future<void> _dispatchMessage({
    required String text,
    required String type,
    String? attachmentName,
    List<int>? attachmentBytes,
    int? durationSecs,
  }) async {
    final id = _consultationId;
    if (id == null || _ended) return;
    final state = context.read<AppState>();

    final res = await state.rtc.sendMessage(
      consultationId: id,
      text: text,
      messageType: type,
      attachmentName: attachmentName,
      attachmentBytes: attachmentBytes,
      durationSecs: durationSecs,
    );
    if (!mounted) return;

    if (res == null || res['success'] != true) {
      setState(() => _errorBanner = 'Message delivery failed. Please check connection and retry.');
      return;
    }

    setState(() => _errorBanner = null);
    if (res['message_item'] is Map) {
      final sent = ConsultationMessageItem.fromJson(Map<String, dynamic>.from(res['message_item']));
      if (!_messages.any((m) => m.id == sent.id)) {
        setState(() {
          _messages.add(sent);
          _lastSyncedId = sent.id;
        });
      }
      _scrollToBottom();
    }
  }

  void _openAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: ConsultTokens.background,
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
                decoration: BoxDecoration(color: ConsultTokens.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Share in Consultation', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(backgroundColor: ConsultTokens.softOrange, child: Icon(Icons.image_outlined, color: ConsultTokens.primaryOrange)),
              title: const Text('Birth Chart / Palm Image', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Send Janma Kundli snapshot to Acharya'),
              onTap: () {
                Navigator.pop(ctx);
                _dispatchMessage(
                  text: 'Shared my Lagna Birth Chart snapshot',
                  type: 'image',
                  attachmentName: 'janma_kundli_chart.png',
                  attachmentBytes: utf8.encode('SWAMI_ASTRO_IMAGE_PAYLOAD'),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: ConsultTokens.softOrange, child: Icon(Icons.description_outlined, color: ConsultTokens.primaryOrange)),
              title: const Text('Kundli & Dasha Report PDF', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Attach detailed planetary report'),
              onTap: () {
                Navigator.pop(ctx);
                _dispatchMessage(
                  text: 'Uploaded Kundli Dasha PDF for review',
                  type: 'document',
                  attachmentName: 'kundli_dasha_report.pdf',
                  attachmentBytes: utf8.encode('%PDF-1.4 Swami Astro Birth Report'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _toggleVoiceRecording() {
    if (_recordingVoice) {
      final recorded = _voiceSecs.clamp(1, 120);
      _voiceTimer?.cancel();
      setState(() {
        _recordingVoice = false;
        _voiceSecs = 0;
      });
      _dispatchMessage(
        text: 'Voice note ($recorded s)',
        type: 'audio',
        attachmentName: 'voice_note_$recorded.m4a',
        attachmentBytes: utf8.encode('SWAMI_AUDIO_VOICE_NOTE_$recorded'),
        durationSecs: recorded,
      );
      return;
    }

    setState(() {
      _recordingVoice = true;
      _voiceSecs = 1;
    });
    _voiceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _recordingVoice) {
        setState(() => _voiceSecs++);
      }
    });
  }

  Future<void> _endChat() async {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    final state = context.read<AppState>();
    final id = _consultationId;
    final mins = (_seconds / 60).ceil().clamp(1, 120);
    if (id != null && !_ended) {
      final res = await state.rtc.endConsultation(consultationId: id, durationMins: mins);
      if (res != null && res['wallet_balance'] is int) {
        state.setWalletBalance(res['wallet_balance'] as int);
      }
      if (res != null && res['consultation'] is Map) {
        state.upsertConsultation(ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation'])));
      }
    }
    if (!mounted) return;
    setState(() => _ended = true);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rate = widget.astrologer.pricePerMin;
    final timeLabel = '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

    if (_insufficientBalance) {
      return Scaffold(
        backgroundColor: ConsultTokens.background,
        appBar: AppBar(title: const Text('Insufficient Balance')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 58, color: ConsultTokens.primaryOrange),
                const SizedBox(height: 14),
                Text(
                  _errorBanner ?? 'Minimum ₹$rate needed to start chat.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.primaryOrange),
                  child: const Text('Recharge Wallet'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_ended && widget.existingConsultation == null) {
      return Scaffold(
        backgroundColor: ConsultTokens.background,
        appBar: AppBar(title: const Text('Consultation Summary')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Color(0xFFE6F6EE),
                  child: Icon(Icons.check_rounded, size: 42, color: ConsultTokens.success),
                ),
                const SizedBox(height: 16),
                const Text('Chat Session Completed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'Duration: $timeLabel (${_billedMins > 0 ? _billedMins : 1}m billed) • Wallet Balance: ₹${state.user.walletBalance}',
                  style: const TextStyle(color: ConsultTokens.secondaryText),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReviewsScreen())),
                  style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.primaryOrange),
                  child: const Text('Rate Experience'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: ConsultTokens.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(6, topPad + 8, 12, 12),
            decoration: const BoxDecoration(
              gradient: ConsultTokens.orangeGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Stack(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        astrologerStudioPortrait(widget.astrologer),
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: widget.astrologer.online ? ConsultTokens.success : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.astrologer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5),
                            ),
                          ),
                          if (widget.astrologer.verified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, size: 14, color: Colors.white),
                          ],
                        ],
                      ),
                      Text(
                        _astroTyping
                            ? 'Typing...'
                            : _disconnected
                                ? 'Reconnecting...'
                                : '$timeLabel • Bal ₹${state.user.walletBalance} (₹$rate/m)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Audio Call',
                  icon: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ConsultationAudioCallScreen(astrologer: widget.astrologer)),
                  ),
                ),
                IconButton(
                  tooltip: 'Video Call',
                  icon: const Icon(Icons.videocam_rounded, color: Colors.white, size: 21),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => ConsultationVideoCallScreen(astrologer: widget.astrologer)),
                  ),
                ),
                if (!_ended)
                  InkWell(
                    onTap: _endChat,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: ConsultTokens.error,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text('End', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
          ),
          if (_disconnected)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: const Text(
                'Internet unstable — reconnecting consultation sync...',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ConsultTokens.text),
              ),
            ),
          if (_errorBanner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ErrorBanner(message: _errorBanner!),
            ),
          Expanded(
            child: _starting
                ? const Center(child: CircularProgressIndicator(color: ConsultTokens.primaryOrange))
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    itemCount: _messages.length + (_astroTyping ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (_astroTyping && i == _messages.length) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: ConsultTokens.border),
                            ),
                            child: Text(
                              '${widget.astrologer.name.split(' ').first} is typing...',
                              style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: ConsultTokens.secondaryText),
                            ),
                          ),
                        );
                      }

                      final m = _messages[i];
                      if (m.senderRole == 'system') {
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: ConsultTokens.softOrange,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              m.body,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11.5, color: ConsultTokens.primaryOrange, fontWeight: FontWeight.w600),
                            ),
                          ),
                        );
                      }

                      final isUser = m.senderRole == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                          decoration: BoxDecoration(
                            gradient: isUser ? ConsultTokens.orangeGradient : null,
                            color: isUser ? null : ConsultTokens.card,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(isUser ? 18 : 4),
                              bottomRight: Radius.circular(isUser ? 4 : 18),
                            ),
                            border: isUser ? null : Border.all(color: ConsultTokens.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (m.messageType == 'image' || m.messageType == 'document')
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isUser ? Colors.white.withValues(alpha: 0.18) : ConsultTokens.softOrange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        m.messageType == 'image' ? Icons.image_rounded : Icons.picture_as_pdf_rounded,
                                        size: 18,
                                        color: isUser ? Colors.white : ConsultTokens.primaryOrange,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          m.attachmentName ?? 'Attachment',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: isUser ? Colors.white : ConsultTokens.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (m.messageType == 'audio')
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _playingAudioMsgId = _playingAudioMsgId == m.id ? null : m.id,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 15,
                                          backgroundColor: isUser ? Colors.white : ConsultTokens.primaryOrange,
                                          child: Icon(
                                            _playingAudioMsgId == m.id ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            size: 18,
                                            color: isUser ? ConsultTokens.primaryOrange : Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Voice Note • ${m.durationSecs ?? 5}s',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isUser ? Colors.white : ConsultTokens.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  m.body,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.35,
                                    color: isUser ? Colors.white : ConsultTokens.text,
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    m.timeLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isUser ? Colors.white70 : ConsultTokens.secondaryText,
                                    ),
                                  ),
                                  if (isUser) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.done_all_rounded,
                                      size: 13,
                                      color: m.readAt != null ? Colors.lightGreenAccent : Colors.white70,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_showEmojiPicker && !_ended)
            Container(
              height: 112,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: ConsultTokens.border)),
              ),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: _emojis.length,
                itemBuilder: (_, idx) => InkWell(
                  onTap: () => _msgCtrl.text += _emojis[idx],
                  child: Center(child: Text(_emojis[idx], style: const TextStyle(fontSize: 22))),
                ),
              ),
            ),
          if (!_ended)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: ConsultTokens.border)),
                ),
                child: _recordingVoice
                    ? Row(
                        children: [
                          const Icon(Icons.fiber_manual_record_rounded, color: ConsultTokens.error, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Recording voice note... ${_voiceSecs}s',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: ConsultTokens.text),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _voiceTimer?.cancel();
                              setState(() {
                                _recordingVoice = false;
                                _voiceSecs = 0;
                              });
                            },
                            child: const Text('Cancel', style: TextStyle(color: ConsultTokens.error)),
                          ),
                          ElevatedButton(
                            onPressed: _toggleVoiceRecording,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ConsultTokens.primaryOrange,
                              minimumSize: const Size(84, 38),
                            ),
                            child: const Text('Send'),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.attach_file_rounded, color: ConsultTokens.secondaryText),
                            onPressed: _openAttachmentSheet,
                            tooltip: 'Attach Image or PDF',
                          ),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: ConsultTokens.background,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: ConsultTokens.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _msgCtrl,
                                      textInputAction: TextInputAction.send,
                                      onSubmitted: (_) => _sendTextMessage(),
                                      onChanged: (v) {
                                        final id = _consultationId;
                                        if (id == null) return;
                                        _typingDebounce?.cancel();
                                        context.read<AppState>().rtc.sendTyping(
                                              consultationId: id,
                                              typing: v.trim().isNotEmpty,
                                            );
                                        _typingDebounce = Timer(const Duration(seconds: 2), () {
                                          if (mounted) {
                                            context.read<AppState>().rtc.sendTyping(
                                                  consultationId: id,
                                                  typing: false,
                                                );
                                          }
                                        });
                                      },
                                      decoration: const InputDecoration(
                                        filled: false,
                                        hintText: 'Write your question...',
                                        hintStyle: TextStyle(fontSize: 13.5, color: ConsultTokens.secondaryText),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.emoji_emotions_outlined,
                                      size: 20,
                                      color: _showEmojiPicker ? ConsultTokens.primaryOrange : ConsultTokens.secondaryText,
                                    ),
                                    onPressed: () => setState(() => _showEmojiPicker = !_showEmojiPicker),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.mic_none_rounded, color: ConsultTokens.primaryOrange),
                            onPressed: _toggleVoiceRecording,
                            tooltip: 'Record Voice Note',
                          ),
                          InkWell(
                            onTap: _sendTextMessage,
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                gradient: ConsultTokens.orangeGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

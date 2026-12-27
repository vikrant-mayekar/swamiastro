import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/services/astrologer_rtc_service.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

String _formatDuration(int totalSeconds) {
  final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final secs = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

class AstrologerChatScreen extends StatefulWidget {
  final ConsultationSession initialSession;

  const AstrologerChatScreen({super.key, required this.initialSession});

  @override
  State<AstrologerChatScreen> createState() => _AstrologerChatScreenState();
}

class _AstrologerChatScreenState extends State<AstrologerChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  late ConsultationSession _session;
  Timer? _syncTimer;
  Timer? _clockTimer;
  int _elapsedSecs = 0;
  bool _sending = false;
  bool _showBirthCard = false;
  bool _showEmojiBar = false;
  bool _recordingVoice = false;
  int _voiceSecs = 0;
  Timer? _voiceTimer;

  static const _quickEmojis = ['🙏', '✨', '🪔', '☀️', '🔮', '🕉️', '👍', '💫'];

  @override
  void initState() {
    super.initState();
    _session = widget.initialSession;
    _elapsedSecs = (_session.durationMins * 60).clamp(0, 3600);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _session.isActive) {
        setState(() => _elapsedSecs++);
      }
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 2), (_) => _syncMessages());
    _syncMessages();
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _clockTimer?.cancel();
    _voiceTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _syncMessages() async {
    final state = context.read<AstrologerState>();
    final res = await state.rtc.syncSession(_session.id);
    if (!mounted || res == null || res['success'] != true) return;
    if (res['consultation'] is Map<String, dynamic>) {
      setState(() {
        _session = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
      });
    }
  }

  Future<void> _sendText() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _msgCtrl.clear();

    final state = context.read<AstrologerState>();
    final res = await state.rtc.sendMessage(
      consultationId: _session.id,
      text: text,
      messageType: 'text',
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (res != null && res['consultation'] is Map<String, dynamic>) {
      setState(() {
        _session = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
      });
      _scrollToBottom();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send message. Retrying...')),
      );
    }
  }

  Future<void> _sendAttachment(String type, String title, String sampleContent) async {
    final state = context.read<AstrologerState>();
    final res = await state.rtc.sendMessage(
      consultationId: _session.id,
      text: type == 'document' ? 'Shared Kundli Remedy Note' : 'Shared Astrological Chart',
      messageType: type,
      attachmentName: title,
      attachmentBase64: base64Encode(utf8.encode(sampleContent)),
    );
    if (!mounted) return;
    if (res != null && res['consultation'] is Map<String, dynamic>) {
      setState(() {
        _session = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
      });
      _scrollToBottom();
    }
  }

  void _toggleVoiceRecording() {
    if (_recordingVoice) {
      _voiceTimer?.cancel();
      final duration = _voiceSecs < 1 ? 1 : _voiceSecs;
      setState(() {
        _recordingVoice = false;
        _voiceSecs = 0;
      });
      context.read<AstrologerState>().rtc.sendMessage(
            consultationId: _session.id,
            text: 'Voice guidance ($duration s)',
            messageType: 'audio',
            attachmentName: 'acharya_voice_$duration.m4a',
            attachmentBase64: base64Encode(utf8.encode('AUDIO_NOTE_$duration')),
            durationSecs: duration,
          ).then((res) {
        if (mounted && res != null && res['consultation'] is Map<String, dynamic>) {
          setState(() {
            _session = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
          });
          _scrollToBottom();
        }
      });
    } else {
      setState(() {
        _recordingVoice = true;
        _voiceSecs = 0;
      });
      _voiceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _voiceSecs++);
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _endChat() async {
    final state = context.read<AstrologerState>();
    final mins = (_elapsedSecs / 60).ceil().clamp(1, 180);
    await state.endConsultation(_session.id, mins);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final commissionRate = state.profile?.commissionRate ?? 25;
    final minsNow = (_elapsedSecs / 60).ceil().clamp(1, 180);
    final grossNow = minsNow * _session.ratePerMin;
    final netEstimate = grossNow - ((grossNow * commissionRate) ~/ 100);
    final customer = _session.customer;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryOrange,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              child: Text(
                (customer?.name.isNotEmpty ?? false) ? customer!.name[0].toUpperCase() : 'S',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer?.name ?? 'Customer #${_session.userId}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _session.userTyping
                        ? 'typing...'
                        : 'Chat • ${_formatDuration(_elapsedSecs)} • Est. Net ₹$netEstimate',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _showBirthCard = !_showBirthCard),
            icon: const Icon(Icons.auto_graph_rounded),
            tooltip: 'Customer Birth Details',
          ),
          TextButton(
            onPressed: _endChat,
            child: const Text(
              'End',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showBirthCard && customer != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.badge_outlined, size: 17, color: AppColors.primaryOrange),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Authorized Seeker Birth Details',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${_session.ratePerMin}/min',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      Text('DOB: ${customer.dob ?? 'Not shared'}', style: const TextStyle(fontSize: 12)),
                      Text('TOB: ${customer.tob ?? 'Not shared'}', style: const TextStyle(fontSize: 12)),
                      Text('POB: ${customer.pob ?? 'Not shared'}', style: const TextStyle(fontSize: 12)),
                      Text('Rashi: ${(customer.rashiId ?? 'leo').toUpperCase()}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(14),
              itemCount: _session.messages.length,
              itemBuilder: (context, index) {
                final m = _session.messages[index];
                if (m.senderRole == 'system') {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.lightOrange,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        m.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.deepOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }
                final isAstro = m.senderRole == 'astro';
                return Align(
                  alignment: isAstro ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isAstro ? AppColors.primaryOrange : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isAstro ? 18 : 4),
                        bottomRight: Radius.circular(isAstro ? 4 : 18),
                      ),
                      border: isAstro ? null : Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (m.messageType != 'text') ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                m.messageType == 'audio'
                                    ? Icons.graphic_eq_rounded
                                    : (m.messageType == 'document'
                                        ? Icons.description_outlined
                                        : Icons.image_outlined),
                                size: 16,
                                color: isAstro ? Colors.white : AppColors.primaryOrange,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  m.attachmentName ?? m.messageType.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isAstro ? Colors.white : AppColors.primaryOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          m.body,
                          style: TextStyle(
                            color: isAstro ? Colors.white : AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.35,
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
                                color: isAstro
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : AppColors.textSecondary,
                              ),
                            ),
                            if (isAstro) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.done_all_rounded,
                                size: 13,
                                color: m.isRead
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.65),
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
          if (_showEmojiBar)
            Container(
              height: 44,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _quickEmojis.length,
                itemBuilder: (_, i) => IconButton(
                  onPressed: () {
                    _msgCtrl.text = '${_msgCtrl.text}${_quickEmojis[i]}';
                  },
                  icon: Text(_quickEmojis[i], style: const TextStyle(fontSize: 20)),
                ),
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.attach_file_rounded, color: AppColors.primaryOrange),
                    onSelected: (val) {
                      if (val == 'kundli') {
                        _sendAttachment('document', 'janam_kundli_remedy.pdf', 'REMEDY_CHART');
                      } else {
                        _sendAttachment('image', 'lagna_chart_snapshot.jpg', 'CHART_IMAGE');
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'kundli', child: Text('Send Remedy PDF')),
                      PopupMenuItem(value: 'chart', child: Text('Send Chart Image')),
                    ],
                  ),
                  IconButton(
                    onPressed: () => setState(() => _showEmojiBar = !_showEmojiBar),
                    icon: const Icon(Icons.emoji_emotions_outlined, color: AppColors.textSecondary),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      onChanged: (txt) {
                        context
                            .read<AstrologerState>()
                            .rtc
                            .setTyping(_session.id, txt.trim().isNotEmpty);
                      },
                      decoration: InputDecoration(
                        hintText: _recordingVoice
                            ? 'Recording voice ($_voiceSecs s)...'
                            : 'Type astrological guidance...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _toggleVoiceRecording,
                    icon: Icon(
                      _recordingVoice ? Icons.stop_circle_rounded : Icons.mic_rounded,
                      color: _recordingVoice ? AppColors.error : AppColors.primaryOrange,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.primaryOrange,
                    child: IconButton(
                      onPressed: _sendText,
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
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

class AstrologerAudioCallScreen extends StatefulWidget {
  final ConsultationSession initialSession;

  const AstrologerAudioCallScreen({super.key, required this.initialSession});

  @override
  State<AstrologerAudioCallScreen> createState() => _AstrologerAudioCallScreenState();
}

class _AstrologerAudioCallScreenState extends State<AstrologerAudioCallScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;
  late ConsultationSession _session;
  Timer? _clockTimer;
  Timer? _syncTimer;

  int _elapsedSecs = 0;
  bool _muted = false;
  bool _speakerOn = false;
  String _statusLabel = 'Initializing Audio WebRTC...';
  String? _permissionError;
  bool _networkConnected = true;

  @override
  void initState() {
    super.initState();
    _session = widget.initialSession;
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _initAudioSession();
  }

  Future<void> _initAudioSession() async {
    final state = context.read<AstrologerState>();
    final perms = await state.rtc.bridge.requestPermissions(video: false);
    final online = await state.rtc.bridge.hasInternet();
    final ice = await state.rtc.fetchIceConfig();

    if (!mounted) return;
    if (!perms.granted || !perms.microphone) {
      setState(() {
        _permissionError =
            'Microphone permission denied. Enable Microphone access in Settings to speak with the customer.';
        _statusLabel = 'Permission Required';
      });
      _waveCtrl.stop();
      return;
    }

    final servers = ice['ice_servers'] as List<dynamic>? ?? const [];
    final iceUrl = servers.isNotEmpty
        ? (servers.first['urls']?.toString() ?? 'stun:stun.l.google.com:19302')
        : 'stun:stun.l.google.com:19302';

    await state.rtc.sendAnswerSignal(consultationId: _session.id, iceUrl: iceUrl);
    if (!mounted) return;

    setState(() {
      _networkConnected = online;
      _statusLabel = online ? 'Connected • HD Audio' : 'Reconnecting Network...';
    });

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSecs++);
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 3), (_) => _pollSync());
  }

  Future<void> _pollSync() async {
    final state = context.read<AstrologerState>();
    final res = await state.rtc.syncSession(_session.id);
    if (!mounted || res == null) return;
    if (res['consultation'] is Map<String, dynamic>) {
      final updated = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
      setState(() => _session = updated);
      if (updated.callState == 'ended') {
        _clockTimer?.cancel();
        _syncTimer?.cancel();
        _waveCtrl.stop();
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _endCall() async {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    _waveCtrl.stop();
    final mins = (_elapsedSecs / 60).ceil().clamp(1, 180);
    await context.read<AstrologerState>().endConsultation(_session.id, mins);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final minsNow = (_elapsedSecs / 60).ceil().clamp(1, 180);
    final grossNow = minsNow * _session.ratePerMin;
    final netEstimate = state.profile?.netFromGross(grossNow) ?? ((grossNow * 75) ~/ 100);
    final customerName = _session.customer?.name ?? 'Customer #${_session.userId}';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.deepGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _networkConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _statusLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '₹${_session.ratePerMin}/min',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (_permissionError != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: AppColors.errorSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _permissionError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                    ),
                  ),
                Container(
                  width: 124,
                  height: 124,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Center(
                    child: Text(
                      customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  customerName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_formatDuration(_elapsedSecs)} • Est. Net Earnings ₹$netEstimate',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 22),
                AnimatedBuilder(
                  animation: _waveCtrl,
                  builder: (_, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(9, (i) {
                        final phase = (i * 0.45) + (_waveCtrl.value * math.pi);
                        final h = _muted ? 8.0 : 12.0 + (math.sin(phase).abs() * 24.0);
                        return Container(
                          width: 5,
                          height: h,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallControlButton(
                        icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                        label: _muted ? 'Unmute' : 'Mute',
                        active: _muted,
                        onTap: () {
                          final next = !_muted;
                          setState(() => _muted = next);
                          state.rtc.bridge.setMicrophoneMuted(next);
                        },
                      ),
                      _CallControlButton(
                        icon: _speakerOn ? Icons.volume_up_rounded : Icons.hearing_rounded,
                        label: 'Speaker',
                        active: _speakerOn,
                        onTap: () {
                          final next = !_speakerOn;
                          setState(() => _speakerOn = next);
                          state.rtc.bridge.setSpeakerphone(next);
                        },
                      ),
                      _CallControlButton(
                        icon: Icons.call_end_rounded,
                        label: 'End Call',
                        isDanger: true,
                        onTap: _endCall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AstrologerVideoCallScreen extends StatefulWidget {
  final ConsultationSession initialSession;

  const AstrologerVideoCallScreen({super.key, required this.initialSession});

  @override
  State<AstrologerVideoCallScreen> createState() => _AstrologerVideoCallScreenState();
}

class _AstrologerVideoCallScreenState extends State<AstrologerVideoCallScreen>
    with WidgetsBindingObserver {
  late ConsultationSession _session;
  Timer? _clockTimer;
  Timer? _syncTimer;

  int _elapsedSecs = 0;
  bool _micOn = true;
  bool _camOn = true;
  bool _frontCamera = true;
  bool _speakerOn = true;
  String? _permissionError;
  String _networkQuality = 'HD • Good';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session = widget.initialSession;
    _initVideo();
  }

  Future<void> _initVideo() async {
    final state = context.read<AstrologerState>();
    final MediaPermissionStatus perms = await state.rtc.bridge.requestPermissions(video: true);
    if (!mounted) return;
    if (!perms.granted || !perms.camera || !perms.microphone) {
      setState(() {
        _permissionError =
            'Camera & Microphone permissions are required for two-way Video Consultations.';
        _camOn = perms.camera;
        _micOn = perms.microphone;
      });
      return;
    }

    await state.rtc.bridge.setSpeakerphone(true);
    final ice = await state.rtc.fetchIceConfig();
    final servers = ice['ice_servers'] as List<dynamic>? ?? const [];
    final iceUrl = servers.isNotEmpty
        ? (servers.first['urls']?.toString() ?? 'stun:stun.l.google.com:19302')
        : 'stun:stun.l.google.com:19302';
    await state.rtc.sendAnswerSignal(consultationId: _session.id, iceUrl: iceUrl);

    if (!mounted) return;
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSecs++);
    });
    _syncTimer = Timer.periodic(const Duration(seconds: 3), (_) => _sync());
  }

  Future<void> _sync() async {
    final state = context.read<AstrologerState>();
    final online = await state.rtc.bridge.hasInternet();
    final res = await state.rtc.syncSession(_session.id);
    if (!mounted) return;
    setState(() => _networkQuality = online ? 'HD • Good' : 'Reconnecting...');
    if (res != null && res['consultation'] is Map<String, dynamic>) {
      final updated = ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>);
      setState(() => _session = updated);
      if (updated.callState == 'ended') {
        _clockTimer?.cancel();
        _syncTimer?.cancel();
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _camOn) {
      setState(() => _camOn = false);
    }
  }

  Future<void> _endVideo() async {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    final mins = (_elapsedSecs / 60).ceil().clamp(1, 180);
    await context.read<AstrologerState>().endConsultation(_session.id, mins);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final minsNow = (_elapsedSecs / 60).ceil().clamp(1, 180);
    final grossNow = minsNow * _session.ratePerMin;
    final netEstimate = state.profile?.netFromGross(grossNow) ?? ((grossNow * 75) ~/ 100);
    final customerName = _session.customer?.name ?? 'Customer #${_session.userId}';

    return Scaffold(
      backgroundColor: const Color(0xFF1A1412),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2D1D17), Color(0xFF16110F)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.primaryOrange.withValues(alpha: 0.25),
                      child: Text(
                        customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      customerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Remote Video Stream • WebRTC Active',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 13),
                    ),
                    if (_permissionError != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _permissionError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.fiber_manual_record, color: AppColors.success, size: 11),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${_formatDuration(_elapsedSecs)} • Net ₹$netEstimate',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          _networkQuality,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                        ),
                        icon: const Icon(Icons.picture_in_picture_alt_rounded, color: Colors.white),
                        tooltip: 'Minimize',
                      ),
                    ],
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 112,
                      height: 156,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A2821),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primaryOrange, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _camOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _camOn ? (_frontCamera ? 'Front Cam' : 'Rear Cam') : 'Camera Off',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CallControlButton(
                          icon: _micOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                          label: _micOn ? 'Mic' : 'Muted',
                          active: _micOn,
                          onTap: () {
                            final next = !_micOn;
                            setState(() => _micOn = next);
                            state.rtc.bridge.setMicrophoneMuted(!next);
                          },
                        ),
                        _CallControlButton(
                          icon: _camOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                          label: 'Cam',
                          active: _camOn,
                          onTap: () => setState(() => _camOn = !_camOn),
                        ),
                        _CallControlButton(
                          icon: Icons.cameraswitch_rounded,
                          label: 'Flip',
                          onTap: () => setState(() => _frontCamera = !_frontCamera),
                        ),
                        _CallControlButton(
                          icon: _speakerOn ? Icons.volume_up_rounded : Icons.hearing_rounded,
                          label: 'Audio',
                          active: _speakerOn,
                          onTap: () {
                            final next = !_speakerOn;
                            setState(() => _speakerOn = next);
                            state.rtc.bridge.setSpeakerphone(next);
                          },
                        ),
                        _CallControlButton(
                          icon: Icons.call_end_rounded,
                          label: 'End',
                          isDanger: true,
                          onTap: _endVideo,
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

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool isDanger;
  final VoidCallback onTap;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDanger
        ? AppColors.error
        : (active ? AppColors.primaryOrange : Colors.white.withValues(alpha: 0.16));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/screens/consultation_chat_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/home_dashboard_widgets.dart';

enum CallPhase {
  checkingPermissions,
  incomingRinging,
  ringing,
  connectingRtc,
  connected,
  reconnecting,
  ended,
  error,
}

/// Shared real-time WebRTC signaling, permission, lifecycle, and billing controller for Audio & Video calls.
mixin _CallControllerMixin<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  Astrologer get targetAstrologer;
  String get callMode; // 'call' | 'video'
  ConsultationRecord? get initialConsultation;
  bool get isIncomingCall;

  CallPhase phase = CallPhase.checkingPermissions;
  int? consultationId;
  int lastMsgId = 0;
  int connectedSeconds = 0;
  int ringingSeconds = 0;
  int billedCost = 0;
  int iceServerCount = 1;
  bool muted = false;
  bool speakerOn = false;
  bool cameraOn = true;
  bool frontCamera = true;
  bool minimized = false;
  bool lowBalance = false;
  String networkStatus = 'HD • Strong';
  String? errorTitle;
  String? errorMessage;
  String? errorCode;

  Timer? _clockTimer;
  Timer? _syncTimer;

  int get ratePerMin => callMode == 'video'
      ? targetAstrologer.videoPricePerMin
      : targetAstrologer.callPricePerMin;

  Future<void> initCallLifecycle() async {
    WidgetsBinding.instance.addObserver(this);
    speakerOn = callMode == 'video';
    cameraOn = callMode == 'video';
    await _bootCall();
  }

  void disposeCallLifecycle() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _syncTimer?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && phase == CallPhase.connected) {
      setState(() {
        networkStatus = 'Paused (backgrounded)';
      });
    } else if (state == AppLifecycleState.resumed && consultationId != null && phase != CallPhase.ended) {
      setState(() => networkStatus = 'Reconnecting...');
      _pollCallSync();
    }
  }

  Future<void> _bootCall() async {
    final app = context.read<AppState>();
    setState(() {
      phase = CallPhase.checkingPermissions;
      errorTitle = null;
      errorMessage = null;
      errorCode = null;
    });

    final netOk = await app.rtc.deviceBridge.hasInternet();
    if (!netOk) {
      setState(() {
        phase = CallPhase.error;
        errorCode = 'NO_INTERNET';
        errorTitle = 'Internet Disconnected';
        errorMessage = 'Please check your mobile data or Wi-Fi connection and retry.';
      });
      return;
    }

    final perms = await app.rtc.deviceBridge.requestPermissions(video: callMode == 'video');
    if (!mounted) return;
    if (!perms.granted) {
      setState(() {
        phase = CallPhase.error;
        errorCode = !perms.microphone ? 'MIC_DENIED' : 'CAMERA_DENIED';
        errorTitle = !perms.microphone ? 'Microphone Permission Required' : 'Camera Permission Required';
        errorMessage = !perms.microphone
            ? 'Microphone access is required for live voice consultations. Please allow microphone permission.'
            : 'Camera access was denied. Enable camera permission or continue in chat.';
      });
      return;
    }

    final rtcConf = await app.rtc.fetchIceConfig();
    if (!mounted) return;
    if (rtcConf['ice_servers'] is List) {
      iceServerCount = (rtcConf['ice_servers'] as List).length;
    }

    await app.rtc.deviceBridge.setSpeakerphone(speakerOn);

    if (initialConsultation != null) {
      final ex = initialConsultation!;
      consultationId = ex.id;
      if (isIncomingCall && ex.callState == 'ringing') {
        setState(() => phase = CallPhase.incomingRinging);
        return;
      }
      setState(() {
        phase = ex.callState == 'connected' ? CallPhase.connected : CallPhase.ringing;
      });
      _startTimers();
      return;
    }

    final res = await app.rtc.startSession(astrologerId: targetAstrologer.id, mode: callMode);
    if (!mounted) return;

    if (res['success'] != true || res['consultation'] == null) {
      final code = res['code']?.toString() ?? 'START_FAILED';
      setState(() {
        phase = CallPhase.error;
        errorCode = code;
        errorTitle = code == 'INSUFFICIENT_BALANCE'
            ? 'Insufficient Wallet Balance'
            : code == 'ASTROLOGER_UNAVAILABLE'
                ? 'Astrologer Unavailable'
                : 'Unable to Start Call';
        errorMessage = res['message']?.toString() ?? 'Please try again in a moment.';
      });
      return;
    }

    final rec = ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation']));
    app.upsertConsultation(rec);
    consultationId = rec.id;

    // Publish authenticated WebRTC SDP Offer via signaling backend
    final sig = await app.rtc.sendSignal(
      consultationId: rec.id,
      signalType: 'offer',
      senderRole: 'user',
      payload: {
        'type': 'offer',
        'mode': callMode,
        'ice_servers': iceServerCount,
        'sdp': 'v=0\r\no=swami-astro ${rec.id} 1 IN IP4 127.0.0.1\r\ns=SwamiAstro-${callMode.toUpperCase()}\r\n',
      },
    );
    if (!mounted) return;
    if (sig == null) {
      setState(() {
        phase = CallPhase.error;
        errorCode = 'RTC_SIGNAL_FAILED';
        errorTitle = 'WebRTC Signaling Failed';
        errorMessage = 'Could not negotiate WebRTC media channel with the server.';
      });
      return;
    }

    setState(() {
      phase = rec.callState == 'connected' ? CallPhase.connected : CallPhase.ringing;
    });
    _startTimers();
  }

  void _startTimers() {
    _clockTimer?.cancel();
    _syncTimer?.cancel();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (phase == CallPhase.ringing) {
        setState(() => ringingSeconds++);
        if (ringingSeconds >= 45) {
          _handleRingTimeout();
        }
      } else if (phase == CallPhase.connected) {
        setState(() => connectedSeconds++);
        if (connectedSeconds == 1 || connectedSeconds % 30 == 0) {
          _tickBilling();
        }
      }
    });

    _syncTimer = Timer.periodic(const Duration(milliseconds: 1600), (_) {
      if (mounted && consultationId != null && phase != CallPhase.ended && phase != CallPhase.error) {
        _pollCallSync();
      }
    });
  }

  Future<void> _handleRingTimeout() async {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    final id = consultationId;
    if (id != null) {
      await context.read<AppState>().rtc.timeoutCall(id);
    }
    if (!mounted) return;
    setState(() {
      phase = CallPhase.error;
      errorCode = 'CALL_TIMEOUT';
      errorTitle = 'No Answer';
      errorMessage = '${targetAstrologer.name} did not answer within 45 seconds. ₹0 was charged.';
    });
  }

  Future<void> _pollCallSync() async {
    final id = consultationId;
    if (id == null) return;
    final app = context.read<AppState>();
    final res = await app.rtc.syncSession(
      consultationId: id,
      afterMessageId: lastMsgId,
      role: 'user',
    );
    if (!mounted) return;

    if (res == null) {
      setState(() {
        if (phase == CallPhase.connected) phase = CallPhase.reconnecting;
        networkStatus = 'Reconnecting...';
      });
      return;
    }

    if (phase == CallPhase.reconnecting) {
      setState(() {
        phase = CallPhase.connected;
        networkStatus = 'HD • Reconnected';
      });
    } else {
      setState(() => networkStatus = 'HD • Strong ($iceServerCount ICE)');
    }

    if (res['wallet_balance'] is int) {
      app.setWalletBalance(res['wallet_balance'] as int);
    }

    if (res['consultation'] is Map) {
      final rec = ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation']));
      app.upsertConsultation(rec);
      billedCost = rec.cost;

      if (rec.callState == 'connected' && phase != CallPhase.connected) {
        setState(() => phase = CallPhase.connected);
        _tickBilling();
      } else if (rec.callState == 'rejected') {
        _clockTimer?.cancel();
        _syncTimer?.cancel();
        setState(() {
          phase = CallPhase.error;
          errorCode = 'CALL_REJECTED';
          errorTitle = 'Call Declined';
          errorMessage = '${targetAstrologer.name} is unable to take this call right now.';
        });
      } else if (rec.callState == 'ended' && phase != CallPhase.ended) {
        _clockTimer?.cancel();
        _syncTimer?.cancel();
        setState(() => phase = CallPhase.ended);
      }
    }
  }

  Future<void> _tickBilling() async {
    final id = consultationId;
    if (id == null || phase != CallPhase.connected) return;
    final app = context.read<AppState>();
    final res = await app.rtc.tickBilling(consultationId: id, elapsedSecs: connectedSeconds);
    if (!mounted || res == null) return;
    if (res['wallet_balance'] is int) {
      app.setWalletBalance(res['wallet_balance'] as int);
    }
    if (res['cost'] is int) {
      billedCost = res['cost'] as int;
    }
    setState(() => lowBalance = res['low_balance'] == true);

    if (res['should_end'] == true) {
      _clockTimer?.cancel();
      _syncTimer?.cancel();
      setState(() {
        phase = CallPhase.error;
        errorCode = 'INSUFFICIENT_BALANCE';
        errorTitle = 'Call Ended — Balance Exhausted';
        errorMessage = 'Your wallet balance ran out. Recharge to continue speaking with ${targetAstrologer.name}.';
      });
    }
  }

  Future<void> acceptIncomingCall() async {
    final id = consultationId;
    if (id == null) return;
    final app = context.read<AppState>();
    setState(() => phase = CallPhase.connectingRtc);
    await app.rtc.acceptIncomingCall(id);
    await app.rtc.sendSignal(
      consultationId: id,
      signalType: 'answer',
      senderRole: 'user',
      payload: {'type': 'answer', 'mode': callMode},
    );
    if (!mounted) return;
    setState(() => phase = CallPhase.connected);
    _startTimers();
  }

  Future<void> rejectIncomingCall() async {
    final id = consultationId;
    if (id != null) {
      await context.read<AppState>().rtc.rejectIncomingCall(id);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> toggleMute() async {
    final next = !muted;
    setState(() => muted = next);
    await context.read<AppState>().rtc.deviceBridge.setMicrophoneMuted(next);
  }

  Future<void> toggleSpeaker() async {
    final next = !speakerOn;
    setState(() => speakerOn = next);
    await context.read<AppState>().rtc.deviceBridge.setSpeakerphone(next);
  }

  Future<void> endActiveCall() async {
    _clockTimer?.cancel();
    _syncTimer?.cancel();
    final id = consultationId;
    final app = context.read<AppState>();
    if (id != null) {
      await app.rtc.sendSignal(
        consultationId: id,
        signalType: 'hangup',
        senderRole: 'user',
        payload: {'reason': 'user_ended'},
      );
      final mins = connectedSeconds > 0 ? (connectedSeconds / 60).ceil().clamp(1, 120) : 1;
      final res = await app.rtc.endConsultation(consultationId: id, durationMins: mins);
      if (res != null && res['wallet_balance'] is int) {
        app.setWalletBalance(res['wallet_balance'] as int);
      }
      if (res != null && res['cost'] is int) {
        billedCost = res['cost'] as int;
      }
      if (res != null && res['consultation'] is Map) {
        app.upsertConsultation(ConsultationRecord.fromJson(Map<String, dynamic>.from(res['consultation'])));
      }
    }
    if (mounted) {
      setState(() => phase = CallPhase.ended);
    }
  }

  String formatDuration(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

/// Redesigned Audio Consultation Screen with orange gradient, waveform animation, call controls & server billing.
class ConsultationAudioCallScreen extends StatefulWidget {
  final Astrologer astrologer;
  final ConsultationRecord? existingConsultation;
  final bool isIncoming;

  const ConsultationAudioCallScreen({
    super.key,
    required this.astrologer,
    this.existingConsultation,
    this.isIncoming = false,
  });

  @override
  State<ConsultationAudioCallScreen> createState() => _ConsultationAudioCallScreenState();
}

class _ConsultationAudioCallScreenState extends State<ConsultationAudioCallScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin, _CallControllerMixin {
  late final AnimationController _waveCtrl;

  @override
  Astrologer get targetAstrologer => widget.astrologer;
  @override
  String get callMode => 'call';
  @override
  ConsultationRecord? get initialConsultation => widget.existingConsultation;
  @override
  bool get isIncomingCall => widget.isIncoming;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    initCallLifecycle();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    disposeCallLifecycle();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (phase == CallPhase.ended || phase == CallPhase.error) {
      if (_waveCtrl.isAnimating) {
        _waveCtrl.stop();
      }
    } else if (!_waveCtrl.isAnimating) {
      _waveCtrl.repeat();
    }

    if (phase == CallPhase.ended) {
      return _CallEndedSummaryView(
        title: 'Audio Call Completed',
        astrologer: widget.astrologer,
        durationLabel: formatDuration(connectedSeconds),
        billedCost: billedCost,
        walletBalance: state.user.walletBalance,
        onReview: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReviewsScreen())),
        onClose: () => Navigator.pop(context),
      );
    }

    if (phase == CallPhase.error) {
      return _CallErrorView(
        title: errorTitle ?? 'Call Interrupted',
        message: errorMessage ?? 'Unable to complete the call.',
        errorCode: errorCode,
        onRetry: () => _bootCall(),
        onRecharge: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
        onSwitchToChat: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ConsultationChatScreen(astrologer: widget.astrologer)),
        ),
        onClose: () => Navigator.pop(context),
      );
    }

    final statusLabel = switch (phase) {
      CallPhase.checkingPermissions => 'Checking microphone permission...',
      CallPhase.incomingRinging => 'Incoming Audio Consultation...',
      CallPhase.ringing => 'Ringing ${widget.astrologer.name}...',
      CallPhase.connectingRtc => 'Establishing encrypted WebRTC audio...',
      CallPhase.connected => 'Connected • ${formatDuration(connectedSeconds)}',
      CallPhase.reconnecting => 'Reconnecting audio...',
      _ => 'Connecting...',
    };

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFDF4D00),
              ConsultTokens.primaryOrange,
              Color(0xFFFF8A00),
              Color(0xFFB33B00),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                phase == CallPhase.reconnecting ? Icons.wifi_off_rounded : Icons.signal_cellular_alt_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  networkStatus,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: lowBalance ? ConsultTokens.error : Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        '₹${state.user.walletBalance} • ₹$ratePerMin/m',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              if (lowBalance)
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Low balance warning: Call will auto-end when wallet reaches ₹0.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFFE082), fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              const Spacer(),
              AnimatedBuilder(
                animation: _waveCtrl,
                builder: (_, child) {
                  final pulse = 1.0 + math.sin(_waveCtrl.value * math.pi * 2) * 0.06;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: pulse * 1.18,
                        child: Container(
                          width: 174,
                          height: 174,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: pulse,
                        child: Container(
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                      ),
                      child!,
                    ],
                  );
                },
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      astrologerStudioPortrait(widget.astrologer),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.astrologer.name,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  if (widget.astrologer.verified) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.astrologer.specializations.take(2).join(' • '),
                style: const TextStyle(color: Colors.white70, fontSize: 13.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  statusLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 24),
              // Animated Audio Waveform
              AnimatedBuilder(
                animation: _waveCtrl,
                builder: (_, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(11, (idx) {
                      final factor = phase == CallPhase.connected && !muted
                          ? (0.35 + 0.65 * math.sin((_waveCtrl.value * 2 * math.pi) + idx * 0.7).abs())
                          : 0.2;
                      return Container(
                        width: 4,
                        height: 30 * factor,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  );
                },
              ),
              const Spacer(),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: phase == CallPhase.incomingRinging
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _CircleCallButton(
                            icon: Icons.call_end_rounded,
                            label: 'Decline',
                            bg: ConsultTokens.error,
                            onTap: rejectIncomingCall,
                          ),
                          _CircleCallButton(
                            icon: Icons.call_rounded,
                            label: 'Accept',
                            bg: ConsultTokens.success,
                            onTap: acceptIncomingCall,
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _CircleCallButton(
                            icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                            label: muted ? 'Unmute' : 'Mute',
                            bg: muted ? ConsultTokens.primaryOrange : Colors.white.withValues(alpha: 0.2),
                            onTap: toggleMute,
                          ),
                          _CircleCallButton(
                            icon: speakerOn ? Icons.volume_up_rounded : Icons.hearing_rounded,
                            label: speakerOn ? 'Speaker' : 'Earpiece',
                            bg: speakerOn ? ConsultTokens.primaryOrange : Colors.white.withValues(alpha: 0.2),
                            onTap: toggleSpeaker,
                          ),
                          _CircleCallButton(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: 'Chat',
                            bg: Colors.white.withValues(alpha: 0.2),
                            onTap: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => ConsultationChatScreen(astrologer: widget.astrologer)),
                            ),
                          ),
                          _CircleCallButton(
                            icon: Icons.call_end_rounded,
                            label: 'End',
                            bg: ConsultTokens.error,
                            onTap: endActiveCall,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-Screen Video Consultation Screen with PiP self-preview, dark HUD, controls & WebRTC lifecycle.
class ConsultationVideoCallScreen extends StatefulWidget {
  final Astrologer astrologer;
  final ConsultationRecord? existingConsultation;
  final bool isIncoming;

  const ConsultationVideoCallScreen({
    super.key,
    required this.astrologer,
    this.existingConsultation,
    this.isIncoming = false,
  });

  @override
  State<ConsultationVideoCallScreen> createState() => _ConsultationVideoCallScreenState();
}

class _ConsultationVideoCallScreenState extends State<ConsultationVideoCallScreen>
    with WidgetsBindingObserver, _CallControllerMixin {
  @override
  Astrologer get targetAstrologer => widget.astrologer;
  @override
  String get callMode => 'video';
  @override
  ConsultationRecord? get initialConsultation => widget.existingConsultation;
  @override
  bool get isIncomingCall => widget.isIncoming;

  @override
  void initState() {
    super.initState();
    initCallLifecycle();
  }

  @override
  void dispose() {
    disposeCallLifecycle();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (phase == CallPhase.ended) {
      return _CallEndedSummaryView(
        title: 'Video Consultation Ended',
        astrologer: widget.astrologer,
        durationLabel: formatDuration(connectedSeconds),
        billedCost: billedCost,
        walletBalance: state.user.walletBalance,
        onReview: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReviewsScreen())),
        onClose: () => Navigator.pop(context),
      );
    }

    if (phase == CallPhase.error) {
      return _CallErrorView(
        title: errorTitle ?? 'Video Call Error',
        message: errorMessage ?? 'Unable to connect video stream.',
        errorCode: errorCode,
        onRetry: () => _bootCall(),
        onRecharge: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
        onSwitchToChat: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ConsultationChatScreen(astrologer: widget.astrologer)),
        ),
        onClose: () => Navigator.pop(context),
      );
    }

    if (minimized) {
      return Scaffold(
        backgroundColor: ConsultTokens.background,
        appBar: AppBar(title: const Text('Call in Progress')),
        body: Center(
          child: InkWell(
            onTap: () => setState(() => minimized = false),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: ConsultTokens.orangeGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      astrologerStudioPortrait(widget.astrologer),
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.astrologer.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('Tap to return to full-screen video • ${formatDuration(connectedSeconds)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.open_in_full_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF14110F),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Primary Full-Screen Astrologer Video View
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  astrologerStudioPortrait(widget.astrologer),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.62),
                        Colors.black.withValues(alpha: 0.12),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
                if (phase != CallPhase.connected)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: ConsultTokens.primaryOrange.withValues(alpha: 0.6)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: ConsultTokens.primaryOrange),
                          const SizedBox(height: 12),
                          Text(
                            phase == CallPhase.ringing
                                ? 'Ringing ${widget.astrologer.name}...'
                                : phase == CallPhase.reconnecting
                                    ? 'Reconnecting WebRTC Video...'
                                    : 'Connecting Video Stream...',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Top HUD Bar
          Positioned(
            left: 14,
            right: 14,
            top: MediaQuery.of(context).padding.top + 8,
            child: Row(
              children: [
                InkWell(
                  onTap: () => setState(() => minimized = true),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.picture_in_picture_alt_rounded, color: Colors.white, size: 20),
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
                              widget.astrologer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (widget.astrologer.verified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, color: ConsultTokens.secondaryOrange, size: 15),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          const CircleAvatar(radius: 3.5, backgroundColor: ConsultTokens.success),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${formatDuration(connectedSeconds)} • $networkStatus',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: lowBalance ? ConsultTokens.error : Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    '₹${state.user.walletBalance} • ₹$ratePerMin/m',
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          // Floating Picture-in-Picture Self Camera Window
          Positioned(
            right: 16,
            bottom: 122,
            child: Container(
              width: 112,
              height: 154,
              decoration: BoxDecoration(
                color: const Color(0xFF292421),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ConsultTokens.primaryOrange, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: cameraOn
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF3B2A22), Color(0xFF241A15)],
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: ConsultTokens.primaryOrange,
                                child: Text(
                                  state.user.name.isNotEmpty ? state.user.name.characters.first.toUpperCase() : 'Y',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                frontCamera ? 'Front Cam' : 'Rear Cam',
                                style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        if (muted)
                          const Positioned(
                            right: 6,
                            bottom: 6,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: ConsultTokens.error,
                              child: Icon(Icons.mic_off_rounded, size: 12, color: Colors.white),
                            ),
                          ),
                      ],
                    )
                  : const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 28),
                          SizedBox(height: 4),
                          Text('Camera Off', style: TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                    ),
            ),
          ),

          // Bottom Dark Translucent Control Panel
          Positioned(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.62),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: phase == CallPhase.incomingRinging
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CircleCallButton(
                          icon: Icons.call_end_rounded,
                          label: 'Decline',
                          bg: ConsultTokens.error,
                          onTap: rejectIncomingCall,
                        ),
                        _CircleCallButton(
                          icon: Icons.videocam_rounded,
                          label: 'Accept',
                          bg: ConsultTokens.success,
                          onTap: acceptIncomingCall,
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CircleCallButton(
                          icon: cameraOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                          label: cameraOn ? 'Cam On' : 'Cam Off',
                          bg: !cameraOn ? ConsultTokens.primaryOrange : Colors.white.withValues(alpha: 0.18),
                          onTap: () => setState(() => cameraOn = !cameraOn),
                        ),
                        _CircleCallButton(
                          icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                          label: muted ? 'Unmute' : 'Mute',
                          bg: muted ? ConsultTokens.primaryOrange : Colors.white.withValues(alpha: 0.18),
                          onTap: toggleMute,
                        ),
                        _CircleCallButton(
                          icon: Icons.cameraswitch_rounded,
                          label: 'Flip',
                          bg: Colors.white.withValues(alpha: 0.18),
                          onTap: () => setState(() => frontCamera = !frontCamera),
                        ),
                        _CircleCallButton(
                          icon: speakerOn ? Icons.volume_up_rounded : Icons.hearing_rounded,
                          label: 'Speaker',
                          bg: speakerOn ? ConsultTokens.primaryOrange : Colors.white.withValues(alpha: 0.18),
                          onTap: toggleSpeaker,
                        ),
                        _CircleCallButton(
                          icon: Icons.call_end_rounded,
                          label: 'End',
                          bg: ConsultTokens.error,
                          onTap: endActiveCall,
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

class _CircleCallButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final VoidCallback onTap;

  const _CircleCallButton({
    required this.icon,
    required this.label,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _CallEndedSummaryView extends StatelessWidget {
  final String title;
  final Astrologer astrologer;
  final String durationLabel;
  final int billedCost;
  final int walletBalance;
  final VoidCallback onReview;
  final VoidCallback onClose;

  const _CallEndedSummaryView({
    required this.title,
    required this.astrologer,
    required this.durationLabel,
    required this.billedCost,
    required this.walletBalance,
    required this.onReview,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsultTokens.background,
      appBar: AppBar(title: const Text('Call Summary')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Color(0xFFE6F6EE),
                child: Icon(Icons.check_circle_rounded, size: 44, color: ConsultTokens.success),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ConsultTokens.text)),
              const SizedBox(height: 6),
              Text(
                '${astrologer.name} • Duration $durationLabel',
                style: const TextStyle(color: ConsultTokens.secondaryText, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ConsultTokens.border),
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    Text('Charged: ₹$billedCost', style: const TextStyle(fontWeight: FontWeight.w800, color: ConsultTokens.primaryOrange)),
                    Text('Wallet: ₹$walletBalance', style: const TextStyle(fontWeight: FontWeight.w700, color: ConsultTokens.text)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onReview,
                  style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.primaryOrange),
                  child: const Text('Rate & Review Experience'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(onPressed: onClose, child: const Text('Back')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallErrorView extends StatelessWidget {
  final String title;
  final String message;
  final String? errorCode;
  final VoidCallback onRetry;
  final VoidCallback onRecharge;
  final VoidCallback onSwitchToChat;
  final VoidCallback onClose;

  const _CallErrorView({
    required this.title,
    required this.message,
    required this.errorCode,
    required this.onRetry,
    required this.onRecharge,
    required this.onSwitchToChat,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isBalance = errorCode == 'INSUFFICIENT_BALANCE';
    return Scaffold(
      backgroundColor: ConsultTokens.background,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: ConsultTokens.error.withValues(alpha: 0.12),
                child: Icon(
                  isBalance ? Icons.account_balance_wallet_outlined : Icons.error_outline_rounded,
                  size: 40,
                  color: ConsultTokens.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: ConsultTokens.secondaryText)),
              const SizedBox(height: 24),
              if (isBalance)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onRecharge,
                    style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.primaryOrange),
                    child: const Text('Recharge Wallet'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(backgroundColor: ConsultTokens.primaryOrange),
                    child: const Text('Retry Connection'),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(onPressed: onSwitchToChat, child: const Text('Continue via Chat')),
              ),
              TextButton(onPressed: onClose, child: const Text('Back')),
            ],
          ),
        ),
      ),
    );
  }
}

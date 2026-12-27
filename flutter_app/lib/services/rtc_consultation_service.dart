import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:swami_astro/services/api_client.dart';

class MediaPermissionStatus {
  final bool granted;
  final bool microphone;
  final bool camera;

  const MediaPermissionStatus({
    required this.granted,
    required this.microphone,
    required this.camera,
  });
}

/// Hardware/OS bridge for microphone, camera permissions, speakerphone & network checks.
class RtcDeviceBridge {
  static const MethodChannel _channel = MethodChannel('com.swamiastro/rtc');

  Future<MediaPermissionStatus> requestPermissions({required bool video}) async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'requestMediaPermissions',
        {'video': video},
      );
      if (res != null) {
        return MediaPermissionStatus(
          granted: res['granted'] == true,
          microphone: res['microphone'] == true,
          camera: res['camera'] == true,
        );
      }
    } on MissingPluginException {
      return MediaPermissionStatus(granted: true, microphone: true, camera: video);
    } on PlatformException {
      return MediaPermissionStatus(granted: false, microphone: false, camera: !video);
    }
    return MediaPermissionStatus(granted: true, microphone: true, camera: video);
  }

  Future<void> setSpeakerphone(bool enabled) async {
    try {
      await _channel.invokeMethod('setSpeakerphone', {'enabled': enabled});
    } catch (_) {}
  }

  Future<void> setMicrophoneMuted(bool muted) async {
    try {
      await _channel.invokeMethod('setMicrophoneMuted', {'muted': muted});
    } catch (_) {}
  }

  Future<bool> hasInternet() async {
    try {
      final res = await _channel.invokeMethod<bool>('checkNetwork');
      return res ?? true;
    } catch (_) {
      return true;
    }
  }
}

/// Real-time Consultation & WebRTC Signaling client backed by Laravel REST + optional WebSocket.
class RtcConsultationService {
  final ApiClient api;
  final RtcDeviceBridge deviceBridge;

  RtcConsultationService({
    required this.api,
    RtcDeviceBridge? deviceBridge,
  }) : deviceBridge = deviceBridge ?? RtcDeviceBridge();

  Future<Map<String, dynamic>> fetchIceConfig() async {
    final res = await api.get('/rtc/config');
    if (res != null && res['success'] == true) {
      return res;
    }
    return {
      'success': false,
      'ice_servers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    };
  }

  Future<Map<String, dynamic>> startSession({
    required int astrologerId,
    required String mode,
  }) async {
    final res = await api.post('/consultations/start', {
      'astrologer_id': astrologerId,
      'mode': mode,
    });
    if (res == null) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Unable to reach Swami Astro server. Check your internet connection.',
      };
    }
    return res;
  }

  Future<Map<String, dynamic>?> syncSession({
    required int consultationId,
    required int afterMessageId,
    String role = 'user',
  }) {
    return api.get('/consultations/$consultationId/sync?after_id=$afterMessageId&role=$role');
  }

  Future<Map<String, dynamic>?> sendSignal({
    required int consultationId,
    required String signalType,
    required String senderRole,
    required Map<String, dynamic> payload,
  }) {
    return api.post('/consultations/$consultationId/signal', {
      'signal_type': signalType,
      'sender_role': senderRole,
      'payload': payload,
    });
  }

  Future<Map<String, dynamic>?> sendMessage({
    required int consultationId,
    required String text,
    String messageType = 'text',
    String? attachmentName,
    List<int>? attachmentBytes,
    int? durationSecs,
    bool asAstrologer = false,
  }) {
    final path = asAstrologer
        ? '/astrologer/consultations/$consultationId/message'
        : '/consultations/$consultationId/message';

    return api.post(path, {
      'text': text,
      'message_type': messageType,
      'attachment_name': ?attachmentName,
      if (attachmentBytes != null) 'attachment_base64': base64Encode(attachmentBytes),
      'duration_secs': ?durationSecs,
    });
  }

  Future<void> sendTyping({
    required int consultationId,
    required bool typing,
    bool asAstrologer = false,
  }) async {
    final path = asAstrologer
        ? '/astrologer/consultations/$consultationId/typing'
        : '/consultations/$consultationId/typing';
    await api.post(path, {'typing': typing});
  }

  Future<void> markRead(int consultationId) async {
    await api.post('/consultations/$consultationId/read', {});
  }

  Future<Map<String, dynamic>?> tickBilling({
    required int consultationId,
    required int elapsedSecs,
  }) {
    return api.post('/consultations/$consultationId/tick', {
      'elapsed_secs': elapsedSecs,
    });
  }

  Future<Map<String, dynamic>?> timeoutCall(int consultationId) {
    return api.post('/consultations/$consultationId/timeout', {});
  }

  Future<Map<String, dynamic>?> endConsultation({
    required int consultationId,
    required int durationMins,
    String reason = 'user_ended',
    bool asAstrologer = false,
  }) {
    final path = asAstrologer
        ? '/astrologer/consultations/$consultationId/end'
        : '/consultations/$consultationId/end';
    return api.post(path, {
      'duration_mins': durationMins,
      if (!asAstrologer) 'reason': reason,
    });
  }

  // Astrologer Workspace APIs
  Future<Map<String, dynamic>?> fetchAstrologerQueue(int astrologerId) {
    return api.get('/astrologer/consultations?astrologer_id=$astrologerId');
  }

  Future<Map<String, dynamic>?> acceptIncomingCall(int consultationId) {
    return api.post('/astrologer/consultations/$consultationId/accept', {});
  }

  Future<Map<String, dynamic>?> rejectIncomingCall(int consultationId) {
    return api.post('/astrologer/consultations/$consultationId/reject', {});
  }
}

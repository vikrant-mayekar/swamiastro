import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:swami_astro_acharya/services/api_client.dart';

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
class AstrologerRtcBridge {
  static const MethodChannel _channel = MethodChannel('com.swamiastro.astrologer/rtc');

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

/// Real-time Consultation & WebRTC Signaling client for Astrologer App.
class AstrologerRtcService {
  final ApiClient api;
  final AstrologerRtcBridge bridge;

  AstrologerRtcService({
    required this.api,
    AstrologerRtcBridge? bridge,
  }) : bridge = bridge ?? AstrologerRtcBridge();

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

  Future<Map<String, dynamic>?> fetchConsultations() {
    return api.get('/astrologer/consultations');
  }

  Future<Map<String, dynamic>?> acceptSession(int consultationId) {
    return api.post('/astrologer/consultations/$consultationId/accept', {});
  }

  Future<Map<String, dynamic>?> rejectSession(int consultationId) {
    return api.post('/astrologer/consultations/$consultationId/reject', {});
  }

  Future<Map<String, dynamic>?> syncSession(int consultationId, {int afterId = 0}) {
    return api.get('/consultations/$consultationId/sync?role=astro&after_id=$afterId');
  }

  Future<Map<String, dynamic>?> sendAnswerSignal({
    required int consultationId,
    required String iceUrl,
  }) {
    final fakeLocalSdp = base64Encode(
      utf8.encode('v=0\r\no=swami-acharya $consultationId IN IP4 0.0.0.0\r\ns=$iceUrl\r\n'),
    );
    return api.post('/consultations/$consultationId/signal', {
      'signal_type': 'answer',
      'sender_role': 'astro',
      'payload': {'type': 'answer', 'sdp': fakeLocalSdp, 'ice': iceUrl},
    });
  }

  Future<Map<String, dynamic>?> sendIceCandidate({
    required int consultationId,
    required Map<String, dynamic> candidate,
  }) {
    return api.post('/consultations/$consultationId/signal', {
      'signal_type': 'ice_candidate',
      'sender_role': 'astro',
      'payload': candidate,
    });
  }

  Future<Map<String, dynamic>?> sendMessage({
    required int consultationId,
    String? text,
    String messageType = 'text',
    String? attachmentName,
    String? attachmentBase64,
    int? durationSecs,
  }) {
    return api.post('/astrologer/consultations/$consultationId/message', {
      'text': ?text,
      'message_type': messageType,
      'attachment_name': ?attachmentName,
      'attachment_base64': ?attachmentBase64,
      'duration_secs': ?durationSecs,
    });
  }

  Future<Map<String, dynamic>?> setTyping(int consultationId, bool typing) {
    return api.post('/astrologer/consultations/$consultationId/typing', {'typing': typing});
  }

  Future<Map<String, dynamic>?> endSession(int consultationId, int durationMins) {
    return api.post('/astrologer/consultations/$consultationId/end', {
      'duration_mins': durationMins < 1 ? 1 : durationMins,
    });
  }
}

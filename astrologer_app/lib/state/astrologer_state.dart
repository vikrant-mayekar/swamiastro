import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/services/api_client.dart';
import 'package:swami_astro_acharya/services/astrologer_rtc_service.dart';

class AstrologerState extends ChangeNotifier {
  final ApiClient api;
  final AstrologerRtcService rtc;

  bool isAuthenticated = false;
  bool loading = false;
  String? lastError;
  String? token;
  String phoneDraft = '';

  AcharyaProfile? profile;
  DashboardPayload dashboard = const DashboardPayload();
  EarningsPayload earnings = const EarningsPayload();
  List<ConsultationSession> consultations = [];
  List<CustomerDirectoryEntry> customers = [];
  Map<String, dynamic> analytics = const {};

  String selectedLanguage = 'English';
  Timer? _poller;
  final Set<int> _dismissedIncomingIds = {};

  AstrologerState({
    ApiClient? apiClient,
    AstrologerRtcService? rtcService,
  })  : api = apiClient ?? ApiClient(),
        rtc = rtcService ?? AstrologerRtcService(api: apiClient ?? ApiClient());

  ConsultationSession? get pendingIncomingSession {
    for (final c in consultations) {
      if (c.isRinging && !_dismissedIncomingIds.contains(c.id)) {
        return c;
      }
    }
    return null;
  }

  void dismissIncomingPrompt(int consultationId) {
    _dismissedIncomingIds.add(consultationId);
    notifyListeners();
  }

  void startRealtimePolling({Duration interval = const Duration(seconds: 4)}) {
    _poller?.cancel();
    if (!isAuthenticated || profile == null || !profile!.isApproved) {
      return;
    }
    _poller = Timer.periodic(interval, (_) {
      refreshConsultationsOnly();
    });
  }

  void stopRealtimePolling() {
    _poller?.cancel();
    _poller = null;
  }

  @override
  void dispose() {
    stopRealtimePolling();
    super.dispose();
  }

  Future<bool> sendOtp(String phone) async {
    loading = true;
    lastError = null;
    phoneDraft = phone.trim();
    notifyListeners();

    final res = await api.post('/astrologer/auth/send-otp', {'phone': phoneDraft});
    loading = false;
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ??
          'Unable to connect to Swami Astro server. Check internet connection.';
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.post('/astrologer/auth/verify-otp', {
      'phone': phone.trim(),
      'otp': otp.trim(),
    });
    loading = false;

    if (res == null) {
      lastError = 'Unable to connect to Swami Astro server.';
      notifyListeners();
      return {'success': false};
    }

    if (res['success'] == true && res['token'] != null) {
      _applyAuthSuccess(res);
      await loadPortalData();
      return {'success': true};
    }

    lastError = res['message']?.toString() ?? 'OTP verification failed.';
    notifyListeners();
    return res;
  }

  Future<bool> loginWithPassword(String phone, String password) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.post('/astrologer/auth/login', {
      'phone': phone.trim(),
      'password': password,
    });
    loading = false;

    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ??
          'Unable to connect to Swami Astro server or invalid credentials.';
      notifyListeners();
      return false;
    }

    _applyAuthSuccess(res);
    await loadPortalData();
    return true;
  }

  Future<bool> registerAstrologer(Map<String, dynamic> payload) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.post('/astrologer/auth/register', payload);
    loading = false;

    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ??
          _extractValidationError(res) ??
          'Unable to submit registration. Please verify your details.';
      notifyListeners();
      return false;
    }

    _applyAuthSuccess(res);
    await loadPortalData();
    return true;
  }

  Future<bool> resubmitVerification(Map<String, dynamic> payload) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.post('/astrologer/verification/resubmit', payload);
    loading = false;

    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Unable to resubmit documents.';
      notifyListeners();
      return false;
    }

    if (res['astrologer'] is Map<String, dynamic>) {
      profile = AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>);
    }
    notifyListeners();
    return true;
  }

  Future<void> refreshVerificationStatus() async {
    final res = await api.get('/astrologer/me');
    if (res != null && res['success'] == true && res['astrologer'] is Map<String, dynamic>) {
      profile = AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>);
      if (profile!.isApproved) {
        await loadPortalData();
        startRealtimePolling();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> loadPortalData() async {
    if (!isAuthenticated) return;
    final results = await Future.wait([
      api.get('/astrologer/dashboard'),
      rtc.fetchConsultations(),
      api.get('/astrologer/earnings'),
      api.get('/astrologer/customers'),
      api.get('/astrologer/analytics'),
    ]);

    final dashRes = results[0];
    final conRes = results[1];
    final earnRes = results[2];
    final custRes = results[3];
    final analyticsRes = results[4];

    if (dashRes != null && dashRes['success'] == true) {
      if (dashRes['astrologer'] is Map<String, dynamic>) {
        profile = AcharyaProfile.fromJson(dashRes['astrologer'] as Map<String, dynamic>);
      }
      dashboard = DashboardPayload.fromJson(dashRes);
    }

    if (conRes != null && conRes['success'] == true) {
      final list = (conRes['consultations'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ConsultationSession.fromJson)
          .toList();
      consultations = list;
    }

    if (earnRes != null && earnRes['success'] == true) {
      earnings = EarningsPayload.fromJson(earnRes);
    }

    if (custRes != null && custRes['success'] == true) {
      customers = (custRes['customers'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CustomerDirectoryEntry.fromJson)
          .toList();
    }

    if (analyticsRes != null && analyticsRes['success'] == true) {
      analytics = analyticsRes;
    }

    startRealtimePolling();
    notifyListeners();
  }

  Future<void> refreshConsultationsOnly() async {
    if (!isAuthenticated) return;
    final conRes = await rtc.fetchConsultations();
    if (conRes != null && conRes['success'] == true) {
      if (conRes['astrologer'] is Map<String, dynamic>) {
        profile = AcharyaProfile.fromJson(conRes['astrologer'] as Map<String, dynamic>);
      }
      consultations = (conRes['consultations'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ConsultationSession.fromJson)
          .toList();
      notifyListeners();
    }
  }

  Future<bool> updateAvailability(String state) async {
    lastError = null;
    final res = await api.post('/astrologer/availability', {
      'availability_state': state,
    });
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Unable to update availability.';
      notifyListeners();
      return false;
    }
    if (res['astrologer'] is Map<String, dynamic>) {
      profile = AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>);
    }
    notifyListeners();
    return true;
  }

  Future<ConsultationSession?> acceptConsultation(int id) async {
    lastError = null;
    final res = await rtc.acceptSession(id);
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Failed to accept consultation.';
      notifyListeners();
      return null;
    }
    await refreshConsultationsOnly();
    final updated = res['consultation'] is Map<String, dynamic>
        ? ConsultationSession.fromJson(res['consultation'] as Map<String, dynamic>)
        : null;
    return updated;
  }

  Future<bool> rejectConsultation(int id) async {
    lastError = null;
    final res = await rtc.rejectSession(id);
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Failed to reject consultation.';
      notifyListeners();
      return false;
    }
    _dismissedIncomingIds.add(id);
    await loadPortalData();
    return true;
  }

  Future<bool> endConsultation(int id, int durationMins) async {
    final res = await rtc.endSession(id, durationMins);
    if (res != null && res['success'] == true) {
      await loadPortalData();
      return true;
    }
    lastError = res?['message']?.toString() ?? 'Unable to end consultation cleanly.';
    notifyListeners();
    return false;
  }

  Future<String?> requestPayout(int amount) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.post('/astrologer/payouts', {'amount': amount});
    loading = false;

    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Withdrawal request failed.';
      notifyListeners();
      return null;
    }
    earnings = EarningsPayload.fromJson(res);
    notifyListeners();
    return res['message']?.toString() ?? 'Payout submitted.';
  }

  Future<bool> updateProfile(Map<String, dynamic> payload) async {
    loading = true;
    lastError = null;
    notifyListeners();

    final res = await api.put('/astrologer/profile', payload);
    loading = false;

    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Unable to update profile.';
      notifyListeners();
      return false;
    }

    if (res['astrologer'] is Map<String, dynamic>) {
      profile = AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>);
    }
    notifyListeners();
    return true;
  }

  void setLanguage(String language) {
    selectedLanguage = language;
    notifyListeners();
    if (isAuthenticated) {
      api.put('/astrologer/profile', {'language': language});
    }
  }

  Future<void> logout() async {
    stopRealtimePolling();
    if (token != null) {
      await api.post('/auth/logout', {});
    }
    isAuthenticated = false;
    token = null;
    api.token = null;
    profile = null;
    consultations = [];
    customers = [];
    dashboard = const DashboardPayload();
    earnings = const EarningsPayload();
    analytics = const {};
    _dismissedIncomingIds.clear();
    notifyListeners();
  }

  void _applyAuthSuccess(Map<String, dynamic> res) {
    token = res['token']?.toString();
    api.token = token;
    isAuthenticated = token != null && token!.isNotEmpty;
    if (res['astrologer'] is Map<String, dynamic>) {
      profile = AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>);
    }
    notifyListeners();
  }

  String? _extractValidationError(Map<String, dynamic>? res) {
    if (res == null) return null;
    final errors = res['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstVal = errors.values.first;
      if (firstVal is List && firstVal.isNotEmpty) {
        return firstVal.first.toString();
      }
    }
    return null;
  }
}

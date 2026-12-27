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
  String userName = '';
  String userPhone = '';
  String userRole = 'astrologer';
  List<String> roles = [];
  List<String> permissions = [];

  AcharyaProfile? profile;
  DashboardPayload dashboard = const DashboardPayload();
  EarningsPayload earnings = const EarningsPayload();
  List<ConsultationSession> consultations = [];
  List<CustomerDirectoryEntry> customers = [];
  Map<String, dynamic> analytics = const {};

  // Admin Control Center state
  AdminOverview adminOverview = const AdminOverview();
  List<AcharyaProfile> adminAstrologers = [];
  List<Map<String, dynamic>> adminPayouts = [];
  List<AdminUserEntry> adminUsers = [];
  List<Map<String, dynamic>> adminConsultations = [];
  List<Map<String, dynamic>> adminBookings = [];
  List<Map<String, dynamic>> adminOrders = [];
  List<Map<String, dynamic>> adminBlogs = [];
  List<Map<String, dynamic>> adminMallItems = [];
  List<Map<String, dynamic>> adminQuestions = [];
  List<Map<String, dynamic>> adminTickets = [];
  List<RoleDef> adminRoles = [];
  List<PermissionDef> adminAllPermissions = [];

  bool hasPermission(String slug) =>
      roles.contains('super_admin') || permissions.contains(slug);

  bool hasAnyPermission(List<String> slugs) => slugs.any(hasPermission);

  bool get hasAnyAdminAccess => roles.contains('super_admin') || permissions.isNotEmpty;

  bool get isPureAdmin => isAuthenticated && profile == null && hasAnyAdminAccess;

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

    if (profile != null) {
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
    }

    if (hasAnyAdminAccess) {
      await loadAdminDashboardData();
    }

    notifyListeners();
  }

  Future<void> loadAdminDashboardData() async {
    if (!isAuthenticated || !hasAnyAdminAccess) return;
    final futures = <Future<void>>[];

    if (hasPermission('admin.dashboard.view')) {
      futures.add(api.get('/admin/overview').then((res) {
        if (res != null && res['success'] == true && res['overview'] is Map<String, dynamic>) {
          adminOverview = AdminOverview.fromJson(res['overview'] as Map<String, dynamic>);
        }
      }));
    }
    if (hasAnyPermission(['astrologers.kyc.review', 'astrologers.manage'])) {
      futures.add(fetchAdminAstrologers());
    }
    if (hasPermission('payouts.manage')) {
      futures.add(fetchAdminPayouts());
    }
    if (hasAnyPermission(['users.manage', 'roles.manage'])) {
      futures.add(fetchAdminUsers());
    }
    if (hasPermission('consultations.monitor')) {
      futures.add(fetchAdminConsultations());
    }
    if (hasPermission('content.manage')) {
      futures.add(fetchAdminContent());
    }
    if (hasPermission('support.manage')) {
      futures.add(fetchAdminSupport());
    }
    if (hasPermission('roles.manage')) {
      futures.add(fetchAdminRoles());
    }

    await Future.wait(futures);
    notifyListeners();
  }

  Future<void> fetchAdminAstrologers({String status = 'all', String q = ''}) async {
    final res = await api.get('/admin/astrologers?status=$status&q=${Uri.encodeComponent(q)}');
    if (res != null && res['success'] == true) {
      adminAstrologers = (res['astrologers'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AcharyaProfile.fromJson)
          .toList();
      notifyListeners();
    }
  }

  Future<String?> verifyAstrologerKyc(int id, String status, String note) async {
    final res = await api.post('/admin/astrologers/$id/verify', {
      'verification_status': status,
      'verification_note': note,
    });
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Failed to update KYC.';
      notifyListeners();
      return null;
    }
    await Future.wait([fetchAdminAstrologers(), loadAdminOverviewOnly()]);
    return res['message']?.toString() ?? 'Updated KYC status.';
  }

  Future<void> loadAdminOverviewOnly() async {
    if (!hasPermission('admin.dashboard.view')) return;
    final res = await api.get('/admin/overview');
    if (res != null && res['success'] == true && res['overview'] is Map<String, dynamic>) {
      adminOverview = AdminOverview.fromJson(res['overview'] as Map<String, dynamic>);
      notifyListeners();
    }
  }

  Future<String?> updateAdminAstroSettings(int id, Map<String, dynamic> payload) async {
    final res = await api.put('/admin/astrologers/$id/settings', payload);
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Failed to update astrologer settings.';
      notifyListeners();
      return null;
    }
    await fetchAdminAstrologers();
    return res['message']?.toString() ?? 'Updated settings.';
  }

  Future<void> fetchAdminPayouts({String status = 'all'}) async {
    final res = await api.get('/admin/payouts?status=$status');
    if (res != null && res['success'] == true) {
      adminPayouts = List<Map<String, dynamic>>.from(res['payouts'] ?? const []);
      notifyListeners();
    }
  }

  Future<String?> processAdminPayout(int id, String status) async {
    final res = await api.post('/admin/payouts/$id/process', {'status': status});
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Failed to process payout.';
      notifyListeners();
      return null;
    }
    await Future.wait([fetchAdminPayouts(), loadAdminOverviewOnly()]);
    return res['message']?.toString() ?? 'Payout updated.';
  }

  Future<void> fetchAdminUsers({String q = ''}) async {
    final res = await api.get('/admin/users?q=${Uri.encodeComponent(q)}');
    if (res != null && res['success'] == true) {
      adminUsers = (res['users'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AdminUserEntry.fromJson)
          .toList();
      notifyListeners();
    }
  }

  Future<String?> adjustAdminWallet(int userId, int amount, String type, String reason) async {
    final res = await api.post('/admin/users/$userId/wallet', {
      'amount': amount,
      'type': type,
      'reason': reason,
    });
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Wallet update failed.';
      notifyListeners();
      return null;
    }
    await fetchAdminUsers();
    return res['message']?.toString() ?? 'Wallet adjusted.';
  }

  Future<String?> toggleSuspendUser(int userId) async {
    final res = await api.post('/admin/users/$userId/suspend', {});
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Unable to update user status.';
      notifyListeners();
      return null;
    }
    await fetchAdminUsers();
    return res['message']?.toString() ?? 'User updated.';
  }

  Future<void> fetchAdminConsultations() async {
    final res = await api.get('/admin/consultations');
    if (res != null && res['success'] == true) {
      adminConsultations = List<Map<String, dynamic>>.from(res['consultations'] ?? const []);
      adminBookings = List<Map<String, dynamic>>.from(res['bookings'] ?? const []);
      adminOrders = List<Map<String, dynamic>>.from(res['orders'] ?? const []);
      notifyListeners();
    }
  }

  Future<String?> forceEndAdminConsultation(int id) async {
    final res = await api.post('/admin/consultations/$id/force-end', {});
    if (res == null || res['success'] != true) {
      return null;
    }
    await fetchAdminConsultations();
    return res['message']?.toString() ?? 'Session terminated.';
  }

  Future<void> fetchAdminContent() async {
    final res = await api.get('/admin/content');
    if (res != null && res['success'] == true) {
      adminBlogs = List<Map<String, dynamic>>.from(res['blogs'] ?? const []);
      adminMallItems = List<Map<String, dynamic>>.from(res['mall_items'] ?? const []);
      notifyListeners();
    }
  }

  Future<bool> createAdminBlog(Map<String, dynamic> payload) async {
    final res = await api.post('/admin/blogs', payload);
    if (res != null && res['success'] == true) {
      await fetchAdminContent();
      return true;
    }
    return false;
  }

  Future<bool> createAdminMallItem(Map<String, dynamic> payload) async {
    final res = await api.post('/admin/astromall', payload);
    if (res != null && res['success'] == true) {
      await fetchAdminContent();
      return true;
    }
    return false;
  }

  Future<void> fetchAdminSupport() async {
    final res = await api.get('/admin/support');
    if (res != null && res['success'] == true) {
      adminQuestions = List<Map<String, dynamic>>.from(res['questions'] ?? const []);
      adminTickets = List<Map<String, dynamic>>.from(res['tickets'] ?? const []);
      notifyListeners();
    }
  }

  Future<bool> answerAdminQuestion(int id, String answer) async {
    final res = await api.post('/admin/questions/$id/answer', {'answer': answer});
    if (res != null && res['success'] == true) {
      await fetchAdminSupport();
      return true;
    }
    return false;
  }

  Future<bool> updateAdminTicket(int id, String status) async {
    final res = await api.post('/admin/tickets/$id/status', {'status': status});
    if (res != null && res['success'] == true) {
      await fetchAdminSupport();
      return true;
    }
    return false;
  }

  Future<String?> broadcastAdminNotice(String title, String body) async {
    final res = await api.post('/admin/notifications/broadcast', {'title': title, 'body': body});
    return res?['success'] == true ? (res?['message']?.toString() ?? 'Sent.') : null;
  }

  Future<void> fetchAdminRoles() async {
    final res = await api.get('/admin/roles');
    if (res != null && res['success'] == true) {
      adminRoles = (res['roles'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(RoleDef.fromJson)
          .toList();
      adminAllPermissions = (res['permissions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(PermissionDef.fromJson)
          .toList();
      notifyListeners();
    }
  }

  Future<bool> createAdminRole(String name, String desc, List<String> permSlugs) async {
    final res = await api.post('/admin/roles', {
      'name': name,
      'description': desc,
      'permission_slugs': permSlugs,
    });
    if (res != null && res['success'] == true) {
      await fetchAdminRoles();
      return true;
    }
    lastError = res?['message']?.toString() ?? 'Unable to create role.';
    notifyListeners();
    return false;
  }

  Future<bool> updateAdminRole(int id, String name, String desc, List<String> permSlugs) async {
    final res = await api.put('/admin/roles/$id', {
      'name': name,
      'description': desc,
      'permission_slugs': permSlugs,
    });
    if (res != null && res['success'] == true) {
      await fetchAdminRoles();
      return true;
    }
    lastError = res?['message']?.toString() ?? 'Unable to update role.';
    notifyListeners();
    return false;
  }

  Future<String?> assignAdminUserRoles(
    int userId,
    List<String> roleSlugs,
    List<String> allowPerms,
  ) async {
    final res = await api.post('/admin/users/$userId/roles', {
      'role_slugs': roleSlugs,
      'allow_permissions': allowPerms,
    });
    if (res == null || res['success'] != true) {
      lastError = res?['message']?.toString() ?? 'Unable to assign roles.';
      notifyListeners();
      return null;
    }
    await Future.wait([fetchAdminUsers(), fetchAdminRoles()]);
    return res['message']?.toString() ?? 'Roles updated.';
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
    userName = '';
    userPhone = '';
    userRole = 'astrologer';
    roles = [];
    permissions = [];
    profile = null;
    consultations = [];
    customers = [];
    dashboard = const DashboardPayload();
    earnings = const EarningsPayload();
    analytics = const {};
    adminOverview = const AdminOverview();
    adminAstrologers = [];
    adminPayouts = [];
    adminUsers = [];
    adminConsultations = [];
    adminBookings = [];
    adminOrders = [];
    adminBlogs = [];
    adminMallItems = [];
    adminQuestions = [];
    adminTickets = [];
    adminRoles = [];
    adminAllPermissions = [];
    _dismissedIncomingIds.clear();
    notifyListeners();
  }

  void _applyAuthSuccess(Map<String, dynamic> res) {
    token = res['token']?.toString();
    api.token = token;
    isAuthenticated = token != null && token!.isNotEmpty;
    if (res['user'] is Map<String, dynamic>) {
      final u = res['user'] as Map<String, dynamic>;
      userName = (u['name'] ?? '').toString();
      userPhone = (u['phone'] ?? '').toString();
      userRole = (u['role'] ?? 'astrologer').toString();
    }
    roles = List<String>.from(res['roles'] ?? const []);
    permissions = List<String>.from(res['permissions'] ?? const []);
    profile = res['astrologer'] is Map<String, dynamic>
        ? AcharyaProfile.fromJson(res['astrologer'] as Map<String, dynamic>)
        : null;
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

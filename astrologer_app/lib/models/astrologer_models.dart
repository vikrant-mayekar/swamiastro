class AcharyaProfile {
  final int id;
  final int? userId;
  final String name;
  final String title;
  final String city;
  final String? avatarUrl;
  final int experienceYears;
  final List<String> specializations;
  final List<String> languages;
  final double rating;
  final int reviewsCount;
  final int consultationsCount;
  final int chatRate;
  final int callRate;
  final int videoRate;
  final int commissionRate;
  final bool online;
  final bool isAvailable;
  final String availabilityState;
  final String statusText;
  final bool verified;
  final String verificationStatus;
  final String? verificationNote;
  final String bio;
  final String? govIdNumber;
  final String? govIdDoc;
  final String? certDoc;
  final String? panNumber;
  final String? bankAccountName;
  final String? bankAccountNumber;
  final String? bankIfsc;
  final bool pushNotifications;
  final bool callAlerts;
  final bool chatAlerts;

  const AcharyaProfile({
    required this.id,
    this.userId,
    required this.name,
    required this.title,
    required this.city,
    this.avatarUrl,
    required this.experienceYears,
    required this.specializations,
    required this.languages,
    required this.rating,
    required this.reviewsCount,
    required this.consultationsCount,
    required this.chatRate,
    required this.callRate,
    required this.videoRate,
    required this.commissionRate,
    required this.online,
    required this.isAvailable,
    required this.availabilityState,
    required this.statusText,
    required this.verified,
    required this.verificationStatus,
    this.verificationNote,
    required this.bio,
    this.govIdNumber,
    this.govIdDoc,
    this.certDoc,
    this.panNumber,
    this.bankAccountName,
    this.bankAccountNumber,
    this.bankIfsc,
    this.pushNotifications = true,
    this.callAlerts = true,
    this.chatAlerts = true,
  });

  factory AcharyaProfile.fromJson(Map<String, dynamic> j) {
    return AcharyaProfile(
      id: (j['id'] as num?)?.toInt() ?? 0,
      userId: (j['user_id'] as num?)?.toInt(),
      name: (j['name'] ?? 'Acharya').toString(),
      title: (j['title'] ?? 'Vedic Acharya').toString(),
      city: (j['city'] ?? 'Varanasi').toString(),
      avatarUrl: j['avatar_url']?.toString(),
      experienceYears: (j['experience_years'] as num?)?.toInt() ?? 1,
      specializations: List<String>.from(j['specializations'] ?? const ['Vedic Astrology']),
      languages: List<String>.from(j['languages'] ?? const ['Hindi', 'English']),
      rating: (j['rating'] as num?)?.toDouble() ?? 5.0,
      reviewsCount: (j['reviews_count'] as num?)?.toInt() ?? 0,
      consultationsCount: (j['consultations_count'] as num?)?.toInt() ?? 0,
      chatRate: (j['price_per_min'] as num?)?.toInt() ?? 30,
      callRate: (j['call_rate_per_minute'] as num?)?.toInt() ?? 40,
      videoRate: (j['video_price_per_min'] as num?)?.toInt() ?? 55,
      commissionRate: (j['commission_rate'] as num?)?.toInt() ?? 25,
      online: j['online'] == true || j['online'] == 1,
      isAvailable: j['is_available'] == true || j['is_available'] == 1,
      availabilityState: (j['availability_state'] ?? 'offline').toString(),
      statusText: (j['status_text'] ?? 'Offline').toString(),
      verified: j['verified'] == true || j['verified'] == 1,
      verificationStatus: (j['verification_status'] ?? 'approved').toString(),
      verificationNote: j['verification_note']?.toString(),
      bio: (j['bio'] ?? '').toString(),
      govIdNumber: j['gov_id_number']?.toString(),
      govIdDoc: j['gov_id_doc']?.toString(),
      certDoc: j['cert_doc']?.toString(),
      panNumber: j['pan_number']?.toString(),
      bankAccountName: j['bank_account_name']?.toString(),
      bankAccountNumber: j['bank_account_number']?.toString(),
      bankIfsc: j['bank_ifsc']?.toString(),
      pushNotifications: j['push_notifications'] != false && j['push_notifications'] != 0,
      callAlerts: j['call_alerts'] != false && j['call_alerts'] != 0,
      chatAlerts: j['chat_alerts'] != false && j['chat_alerts'] != 0,
    );
  }

  int netFromGross(int gross) {
    final fee = (gross * commissionRate) ~/ 100;
    return (gross - fee).clamp(0, gross);
  }

  bool get isApproved => verificationStatus == 'approved';
}

class CustomerBrief {
  final int id;
  final String name;
  final String? gender;
  final String? dob;
  final String? tob;
  final String? pob;
  final String? rashiId;
  final int? walletBalance;

  const CustomerBrief({
    required this.id,
    required this.name,
    this.gender,
    this.dob,
    this.tob,
    this.pob,
    this.rashiId,
    this.walletBalance,
  });

  factory CustomerBrief.fromJson(Map<String, dynamic> j) {
    return CustomerBrief(
      id: (j['id'] as num?)?.toInt() ?? 0,
      name: (j['name'] ?? 'Seeker').toString(),
      gender: j['gender']?.toString(),
      dob: j['dob']?.toString(),
      tob: j['tob']?.toString(),
      pob: j['pob']?.toString(),
      rashiId: j['rashi_id']?.toString(),
      walletBalance: (j['wallet_balance'] as num?)?.toInt(),
    );
  }
}

class ConsultationMessageItem {
  final int id;
  final String senderRole;
  final String messageType;
  final String body;
  final String? attachmentName;
  final String? attachmentUrl;
  final int? durationSecs;
  final bool isRead;
  final String timeLabel;

  const ConsultationMessageItem({
    required this.id,
    required this.senderRole,
    required this.messageType,
    required this.body,
    this.attachmentName,
    this.attachmentUrl,
    this.durationSecs,
    required this.isRead,
    required this.timeLabel,
  });

  factory ConsultationMessageItem.fromJson(Map<String, dynamic> j) {
    final created = j['created_at']?.toString() ?? '';
    var hhmm = 'Now';
    if (created.length >= 16 && created.contains('T')) {
      hhmm = created.substring(11, 16);
    }
    return ConsultationMessageItem(
      id: (j['id'] as num?)?.toInt() ?? 0,
      senderRole: (j['sender_role'] ?? 'user').toString(),
      messageType: (j['message_type'] ?? 'text').toString(),
      body: (j['body'] ?? '').toString(),
      attachmentName: j['attachment_name']?.toString(),
      attachmentUrl: j['attachment_url']?.toString(),
      durationSecs: (j['duration_secs'] as num?)?.toInt(),
      isRead: j['read_at'] != null,
      timeLabel: hhmm,
    );
  }
}

class ConsultationSession {
  final int id;
  final int userId;
  final int astrologerId;
  final String mode;
  final String status;
  final String callState;
  final String? endReason;
  final int durationMins;
  final int cost;
  final int ratePerMin;
  final String lastMessage;
  final bool userTyping;
  final int unreadAstroCount;
  final CustomerBrief? customer;
  final List<ConsultationMessageItem> messages;
  final DateTime? createdAt;

  const ConsultationSession({
    required this.id,
    required this.userId,
    required this.astrologerId,
    required this.mode,
    required this.status,
    required this.callState,
    this.endReason,
    required this.durationMins,
    required this.cost,
    required this.ratePerMin,
    required this.lastMessage,
    required this.userTyping,
    required this.unreadAstroCount,
    this.customer,
    required this.messages,
    this.createdAt,
  });

  factory ConsultationSession.fromJson(Map<String, dynamic> j) {
    final msgList = (j['structured_messages'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ConsultationMessageItem.fromJson)
        .toList();

    return ConsultationSession(
      id: (j['id'] as num?)?.toInt() ?? 0,
      userId: (j['user_id'] as num?)?.toInt() ?? 0,
      astrologerId: (j['astrologer_id'] as num?)?.toInt() ?? 0,
      mode: (j['mode'] ?? 'chat').toString(),
      status: (j['status'] ?? 'Active').toString(),
      callState: (j['call_state'] ?? 'connected').toString(),
      endReason: j['end_reason']?.toString(),
      durationMins: (j['duration_mins'] as num?)?.toInt() ?? 1,
      cost: (j['cost'] as num?)?.toInt() ?? 0,
      ratePerMin: (j['rate_per_min'] as num?)?.toInt() ?? 30,
      lastMessage: (j['last_message'] ?? '').toString(),
      userTyping: j['user_typing'] == true,
      unreadAstroCount: (j['unread_astro_count'] as num?)?.toInt() ?? 0,
      customer: j['user'] is Map<String, dynamic>
          ? CustomerBrief.fromJson(j['user'] as Map<String, dynamic>)
          : null,
      messages: msgList,
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'].toString())
          : null,
    );
  }

  bool get isRinging => callState == 'ringing' && status == 'Ringing';
  bool get isActive => callState == 'connected' || status == 'Active';
}

class ChartBarPoint {
  final String label;
  final int amount;
  final int count;

  const ChartBarPoint({
    required this.label,
    required this.amount,
    required this.count,
  });

  factory ChartBarPoint.fromJson(Map<String, dynamic> j) => ChartBarPoint(
        label: (j['label'] ?? '').toString(),
        amount: (j['amount'] as num?)?.toInt() ?? 0,
        count: (j['count'] as num?)?.toInt() ?? 0,
      );
}

class DashboardPayload {
  final int todayEarnings;
  final int totalEarnings;
  final int grossEarnings;
  final int commissionRate;
  final int totalConsultations;
  final int totalMinutes;
  final double averageRating;
  final int totalCustomers;
  final int incomingRequests;
  final Map<String, List<ChartBarPoint>> earningsChart;
  final List<Map<String, dynamic>> recentCustomers;
  final List<Map<String, dynamic>> upcomingBookings;
  final int completionRate;
  final double avgDurationMins;
  final String responseTimeLabel;
  final int repeatCustomersPct;

  const DashboardPayload({
    this.todayEarnings = 0,
    this.totalEarnings = 0,
    this.grossEarnings = 0,
    this.commissionRate = 25,
    this.totalConsultations = 0,
    this.totalMinutes = 0,
    this.averageRating = 5.0,
    this.totalCustomers = 0,
    this.incomingRequests = 0,
    this.earningsChart = const {},
    this.recentCustomers = const [],
    this.upcomingBookings = const [],
    this.completionRate = 100,
    this.avgDurationMins = 0,
    this.responseTimeLabel = '< 12 sec',
    this.repeatCustomersPct = 0,
  });

  factory DashboardPayload.fromJson(Map<String, dynamic> j) {
    final stats = (j['stats'] as Map<String, dynamic>?) ?? {};
    final chartRaw = (j['earnings_chart'] as Map<String, dynamic>?) ?? {};
    final perf = (j['performance'] as Map<String, dynamic>?) ?? {};

    Map<String, List<ChartBarPoint>> parsedChart = {};
    for (final entry in chartRaw.entries) {
      final list = (entry.value as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChartBarPoint.fromJson)
          .toList();
      parsedChart[entry.key] = list;
    }

    return DashboardPayload(
      todayEarnings: (stats['today_earnings'] as num?)?.toInt() ?? 0,
      totalEarnings: (stats['total_earnings'] as num?)?.toInt() ?? 0,
      grossEarnings: (stats['gross_earnings'] as num?)?.toInt() ?? 0,
      commissionRate: (stats['commission_rate'] as num?)?.toInt() ?? 25,
      totalConsultations: (stats['total_consultations'] as num?)?.toInt() ?? 0,
      totalMinutes: (stats['total_minutes'] as num?)?.toInt() ?? 0,
      averageRating: (stats['average_rating'] as num?)?.toDouble() ?? 5.0,
      totalCustomers: (stats['total_customers'] as num?)?.toInt() ?? 0,
      incomingRequests: (stats['incoming_requests'] as num?)?.toInt() ?? 0,
      earningsChart: parsedChart,
      recentCustomers: List<Map<String, dynamic>>.from(j['recent_customers'] ?? const []),
      upcomingBookings: List<Map<String, dynamic>>.from(j['upcoming_bookings'] ?? const []),
      completionRate: (perf['completion_rate'] as num?)?.toInt() ?? 100,
      avgDurationMins: (perf['avg_duration_mins'] as num?)?.toDouble() ?? 0,
      responseTimeLabel: (perf['response_time_label'] ?? '< 12 sec').toString(),
      repeatCustomersPct: (perf['repeat_customers_pct'] as num?)?.toInt() ?? 0,
    );
  }
}

class PayoutRecord {
  final int id;
  final String payoutCode;
  final int grossAmount;
  final int commissionAmount;
  final int netAmount;
  final String bankSummary;
  final String status;

  const PayoutRecord({
    required this.id,
    required this.payoutCode,
    required this.grossAmount,
    required this.commissionAmount,
    required this.netAmount,
    required this.bankSummary,
    required this.status,
  });

  factory PayoutRecord.fromJson(Map<String, dynamic> j) => PayoutRecord(
        id: (j['id'] as num?)?.toInt() ?? 0,
        payoutCode: (j['payout_code'] ?? '').toString(),
        grossAmount: (j['gross_amount'] as num?)?.toInt() ?? 0,
        commissionAmount: (j['commission_amount'] as num?)?.toInt() ?? 0,
        netAmount: (j['net_amount'] as num?)?.toInt() ?? 0,
        bankSummary: (j['bank_summary'] ?? '').toString(),
        status: (j['status'] ?? 'Processing').toString(),
      );
}

class EarningsPayload {
  final int todayEarnings;
  final int weeklyEarnings;
  final int monthlyEarnings;
  final int totalGrossEarnings;
  final int platformCommission;
  final int totalNetEarnings;
  final int commissionRate;
  final int completedConsultations;
  final int pendingSettlement;
  final int withdrawnAmount;
  final int availablePayoutBalance;
  final List<PayoutRecord> payouts;
  final List<Map<String, dynamic>> consultationLedger;

  const EarningsPayload({
    this.todayEarnings = 0,
    this.weeklyEarnings = 0,
    this.monthlyEarnings = 0,
    this.totalGrossEarnings = 0,
    this.platformCommission = 0,
    this.totalNetEarnings = 0,
    this.commissionRate = 25,
    this.completedConsultations = 0,
    this.pendingSettlement = 0,
    this.withdrawnAmount = 0,
    this.availablePayoutBalance = 0,
    this.payouts = const [],
    this.consultationLedger = const [],
  });

  factory EarningsPayload.fromJson(Map<String, dynamic> j) {
    final s = (j['summary'] as Map<String, dynamic>?) ?? {};
    final payoutList = (j['payouts'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(PayoutRecord.fromJson)
        .toList();
    return EarningsPayload(
      todayEarnings: (s['today_earnings'] as num?)?.toInt() ?? 0,
      weeklyEarnings: (s['weekly_earnings'] as num?)?.toInt() ?? 0,
      monthlyEarnings: (s['monthly_earnings'] as num?)?.toInt() ?? 0,
      totalGrossEarnings: (s['total_gross_earnings'] as num?)?.toInt() ?? 0,
      platformCommission: (s['platform_commission'] as num?)?.toInt() ?? 0,
      totalNetEarnings: (s['total_net_earnings'] as num?)?.toInt() ?? 0,
      commissionRate: (s['commission_rate'] as num?)?.toInt() ?? 25,
      completedConsultations: (s['completed_consultations'] as num?)?.toInt() ?? 0,
      pendingSettlement: (s['pending_settlement'] as num?)?.toInt() ?? 0,
      withdrawnAmount: (s['withdrawn_amount'] as num?)?.toInt() ?? 0,
      availablePayoutBalance: (s['available_payout_balance'] as num?)?.toInt() ?? 0,
      payouts: payoutList,
      consultationLedger:
          List<Map<String, dynamic>>.from(j['consultation_ledger'] ?? const []),
    );
  }
}

class CustomerDirectoryEntry {
  final int userId;
  final String name;
  final String gender;
  final String dob;
  final String tob;
  final String pob;
  final String rashiId;
  final int totalConsultations;
  final int chatCount;
  final int callCount;
  final int videoCount;
  final int totalMinutes;
  final int netEarned;
  final Map<String, dynamic>? review;
  final List<Map<String, dynamic>> history;

  const CustomerDirectoryEntry({
    required this.userId,
    required this.name,
    required this.gender,
    required this.dob,
    required this.tob,
    required this.pob,
    required this.rashiId,
    required this.totalConsultations,
    required this.chatCount,
    required this.callCount,
    required this.videoCount,
    required this.totalMinutes,
    required this.netEarned,
    this.review,
    this.history = const [],
  });

  factory CustomerDirectoryEntry.fromJson(Map<String, dynamic> j) => CustomerDirectoryEntry(
        userId: (j['user_id'] as num?)?.toInt() ?? 0,
        name: (j['name'] ?? 'Seeker').toString(),
        gender: (j['gender'] ?? 'Not shared').toString(),
        dob: (j['dob'] ?? 'Not shared').toString(),
        tob: (j['tob'] ?? 'Not shared').toString(),
        pob: (j['pob'] ?? 'Not shared').toString(),
        rashiId: (j['rashi_id'] ?? 'aries').toString(),
        totalConsultations: (j['total_consultations'] as num?)?.toInt() ?? 0,
        chatCount: (j['chat_count'] as num?)?.toInt() ?? 0,
        callCount: (j['call_count'] as num?)?.toInt() ?? 0,
        videoCount: (j['video_count'] as num?)?.toInt() ?? 0,
        totalMinutes: (j['total_minutes'] as num?)?.toInt() ?? 0,
        netEarned: (j['net_earned'] as num?)?.toInt() ?? 0,
        review: j['review'] is Map<String, dynamic>
            ? j['review'] as Map<String, dynamic>
            : null,
        history: List<Map<String, dynamic>>.from(j['history'] ?? const []),
      );
}

class PermissionDef {
  final int id;
  final String slug;
  final String name;
  final String group;

  const PermissionDef({
    required this.id,
    required this.slug,
    required this.name,
    required this.group,
  });

  factory PermissionDef.fromJson(Map<String, dynamic> j) => PermissionDef(
        id: (j['id'] as num?)?.toInt() ?? 0,
        slug: (j['slug'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        group: (j['group'] ?? 'general').toString(),
      );
}

class RoleDef {
  final int id;
  final String slug;
  final String name;
  final String description;
  final bool isSystem;
  final int usersCount;
  final List<PermissionDef> permissions;

  const RoleDef({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.isSystem,
    required this.usersCount,
    required this.permissions,
  });

  factory RoleDef.fromJson(Map<String, dynamic> j) => RoleDef(
        id: (j['id'] as num?)?.toInt() ?? 0,
        slug: (j['slug'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        isSystem: j['is_system'] == true || j['is_system'] == 1,
        usersCount: (j['users_count'] as num?)?.toInt() ?? 0,
        permissions: (j['permissions'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PermissionDef.fromJson)
            .toList(),
      );
}

class AdminOverview {
  final int totalUsers;
  final int totalAstrologers;
  final int approvedAstrologers;
  final int pendingKyc;
  final int onlineAstrologers;
  final int liveConsultations;
  final int completedConsultations;
  final int grossRevenue;
  final int platformCommissionRevenue;
  final int pendingPayoutCount;
  final int pendingPayoutAmount;
  final int openTickets;
  final int unansweredQuestions;
  final int mallOrdersCount;

  const AdminOverview({
    this.totalUsers = 0,
    this.totalAstrologers = 0,
    this.approvedAstrologers = 0,
    this.pendingKyc = 0,
    this.onlineAstrologers = 0,
    this.liveConsultations = 0,
    this.completedConsultations = 0,
    this.grossRevenue = 0,
    this.platformCommissionRevenue = 0,
    this.pendingPayoutCount = 0,
    this.pendingPayoutAmount = 0,
    this.openTickets = 0,
    this.unansweredQuestions = 0,
    this.mallOrdersCount = 0,
  });

  factory AdminOverview.fromJson(Map<String, dynamic> j) => AdminOverview(
        totalUsers: (j['total_users'] as num?)?.toInt() ?? 0,
        totalAstrologers: (j['total_astrologers'] as num?)?.toInt() ?? 0,
        approvedAstrologers: (j['approved_astrologers'] as num?)?.toInt() ?? 0,
        pendingKyc: (j['pending_kyc'] as num?)?.toInt() ?? 0,
        onlineAstrologers: (j['online_astrologers'] as num?)?.toInt() ?? 0,
        liveConsultations: (j['live_consultations'] as num?)?.toInt() ?? 0,
        completedConsultations: (j['completed_consultations'] as num?)?.toInt() ?? 0,
        grossRevenue: (j['gross_revenue'] as num?)?.toInt() ?? 0,
        platformCommissionRevenue: (j['platform_commission_revenue'] as num?)?.toInt() ?? 0,
        pendingPayoutCount: (j['pending_payout_count'] as num?)?.toInt() ?? 0,
        pendingPayoutAmount: (j['pending_payout_amount'] as num?)?.toInt() ?? 0,
        openTickets: (j['open_tickets'] as num?)?.toInt() ?? 0,
        unansweredQuestions: (j['unanswered_questions'] as num?)?.toInt() ?? 0,
        mallOrdersCount: (j['mall_orders_count'] as num?)?.toInt() ?? 0,
      );
}

class AdminUserEntry {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String role;
  final int walletBalance;
  final bool isSuspended;
  final List<String> rbacRoleSlugs;
  final List<String> rbacRoleNames;
  final List<String> effectivePermissions;

  const AdminUserEntry({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.walletBalance,
    required this.isSuspended,
    required this.rbacRoleSlugs,
    required this.rbacRoleNames,
    required this.effectivePermissions,
  });

  factory AdminUserEntry.fromJson(Map<String, dynamic> j) {
    final rList = (j['rbac_roles'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    return AdminUserEntry(
      id: (j['id'] as num?)?.toInt() ?? 0,
      name: (j['name'] ?? '').toString(),
      phone: (j['phone'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      role: (j['role'] ?? 'customer').toString(),
      walletBalance: (j['wallet_balance'] as num?)?.toInt() ?? 0,
      isSuspended: j['is_suspended'] == true || j['is_suspended'] == 1,
      rbacRoleSlugs: rList.map((r) => (r['slug'] ?? '').toString()).toList(),
      rbacRoleNames: rList.map((r) => (r['name'] ?? '').toString()).toList(),
      effectivePermissions: List<String>.from(j['effective_permissions'] ?? const []),
    );
  }
}

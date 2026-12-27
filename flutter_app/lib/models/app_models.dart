class UserProfile {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String gender;
  final String dob;
  final String tob;
  final String pob;
  final String rashiId;
  final String language;
  final String themeColor;
  final int walletBalance;
  final bool hasDailyPass;

  const UserProfile({
    this.id = 1,
    required this.name,
    required this.phone,
    required this.email,
    required this.gender,
    required this.dob,
    required this.tob,
    required this.pob,
    required this.rashiId,
    this.language = 'en',
    this.themeColor = '#F57C00',
    this.walletBalance = 450,
    this.hasDailyPass = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    return UserProfile(
      id: (j['id'] as num?)?.toInt() ?? 1,
      name: j['name']?.toString() ?? 'Aarav Sharma',
      phone: j['phone']?.toString() ?? '9876543210',
      email: j['email']?.toString() ?? 'aarav@swamiastro.in',
      gender: j['gender']?.toString() ?? 'Male',
      dob: j['dob']?.toString() ?? '14 Aug 1996',
      tob: j['tob']?.toString() ?? '07:45 AM',
      pob: j['pob']?.toString() ?? 'Jaipur, Rajasthan',
      rashiId: j['rashi_id']?.toString() ?? 'leo',
      language: j['language']?.toString() ?? 'en',
      themeColor: j['theme_color']?.toString() ?? '#F57C00',
      walletBalance: (j['wallet_balance'] as num?)?.toInt() ?? 450,
      hasDailyPass: j['has_daily_pass'] == true || j['has_daily_pass'] == 1,
    );
  }

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? gender,
    String? dob,
    String? tob,
    String? pob,
    String? rashiId,
    String? language,
    String? themeColor,
    int? walletBalance,
    bool? hasDailyPass,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      tob: tob ?? this.tob,
      pob: pob ?? this.pob,
      rashiId: rashiId ?? this.rashiId,
      language: language ?? this.language,
      themeColor: themeColor ?? this.themeColor,
      walletBalance: walletBalance ?? this.walletBalance,
      hasDailyPass: hasDailyPass ?? this.hasDailyPass,
    );
  }
}

class AstrologerReview {
  final String author;
  final int rating;
  final String date;
  final String comment;
  final String tag;

  const AstrologerReview({
    required this.author,
    required this.rating,
    required this.date,
    required this.comment,
    required this.tag,
  });

  factory AstrologerReview.fromJson(Map<String, dynamic> j) => AstrologerReview(
        author: j['author_name']?.toString() ?? j['author']?.toString() ?? 'Seeker',
        rating: (j['rating'] as num?)?.toInt() ?? 5,
        date: j['date_label']?.toString() ?? j['date']?.toString() ?? 'Recently',
        comment: j['comment']?.toString() ?? '',
        tag: j['tag']?.toString() ?? 'Vedic',
      );
}

class Astrologer {
  final int id;
  final String slug;
  final String name;
  final String title;
  final int experienceYears;
  final List<String> specializations;
  final List<String> languages;
  final double rating;
  final int reviewsCount;
  final int consultationsCount;
  final int pricePerMin;
  final int callPricePerMin;
  final int videoPricePerMin;
  final bool online;
  final bool verified;
  final String statusText;
  final bool isCelebrity;
  final List<String> modes;
  final String bio;
  final String credentials;
  final Map<String, dynamic> avatarConfig;
  final String nextAvailable;
  final List<AstrologerReview> reviews;

  const Astrologer({
    required this.id,
    this.slug = '',
    required this.name,
    required this.title,
    required this.experienceYears,
    required this.specializations,
    required this.languages,
    required this.rating,
    required this.reviewsCount,
    required this.consultationsCount,
    required this.pricePerMin,
    int? callPricePerMin,
    required this.videoPricePerMin,
    required this.online,
    this.verified = true,
    required this.statusText,
    required this.isCelebrity,
    required this.modes,
    required this.bio,
    required this.credentials,
    required this.avatarConfig,
    required this.nextAvailable,
    this.reviews = const [],
  }) : callPricePerMin = callPricePerMin ?? pricePerMin;

  factory Astrologer.fromJson(Map<String, dynamic> j) {
    final chatRate = (j['chat_rate_per_minute'] as num?)?.toInt() ??
        (j['price_per_min'] as num?)?.toInt() ??
        25;
    final callRate = (j['call_rate_per_minute'] as num?)?.toInt() ?? chatRate;
    final videoRate = (j['video_rate_per_minute'] as num?)?.toInt() ??
        (j['video_price_per_min'] as num?)?.toInt() ??
        40;
    final specs = List<String>.from(j['specialities'] ?? j['specializations'] ?? []);
    final isOn = j['is_online'] == true || j['is_online'] == 1 || j['online'] == true || j['online'] == 1;
    final isVer = j['is_verified'] == true || j['is_verified'] == 1 || j['verified'] == true || j['verified'] == 1;

    return Astrologer(
      id: (j['id'] as num?)?.toInt() ?? 1,
      slug: j['slug']?.toString() ?? '',
      name: j['display_name']?.toString() ?? j['name']?.toString() ?? '',
      title: j['title']?.toString() ?? (specs.isNotEmpty ? '${specs.first} Expert' : 'Vedic Astrologer'),
      experienceYears: (j['experience_years'] as num?)?.toInt() ?? 10,
      specializations: specs,
      languages: List<String>.from(j['languages'] ?? []),
      rating: (j['rating'] as num?)?.toDouble() ?? 4.8,
      reviewsCount: (j['review_count'] as num?)?.toInt() ?? (j['reviews_count'] as num?)?.toInt() ?? 100,
      consultationsCount: (j['total_consultations'] as num?)?.toInt() ?? (j['consultations_count'] as num?)?.toInt() ?? 1000,
      pricePerMin: chatRate,
      callPricePerMin: callRate,
      videoPricePerMin: videoRate,
      online: isOn,
      verified: isVer,
      statusText: j['status_text']?.toString() ?? (isOn ? 'Online' : 'Offline'),
      isCelebrity: j['is_celebrity'] == true || j['is_celebrity'] == 1 || ((j['rating'] as num?)?.toDouble() ?? 0) >= 4.7,
      modes: List<String>.from(j['modes'] ?? ['chat', 'call', 'video']),
      bio: j['bio']?.toString() ?? '',
      credentials: j['education']?.toString() ?? j['credentials']?.toString() ?? 'Jyotish Acharya',
      avatarConfig: Map<String, dynamic>.from(j['avatar_config'] ?? {}),
      nextAvailable: j['next_available']?.toString() ?? (isOn ? 'Available Now' : 'Back Soon'),
      reviews: (j['reviews'] as List? ?? [])
          .map((e) => AstrologerReview.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ZodiacSign {
  final String id;
  final String name;
  final String sanskrit;
  final String dates;
  final String ruler;
  final String luckyColor;
  final int luckyNumber;
  final String daily;
  final Map<String, int> scores;

  const ZodiacSign({
    required this.id,
    required this.name,
    required this.sanskrit,
    required this.dates,
    required this.ruler,
    required this.luckyColor,
    required this.luckyNumber,
    required this.daily,
    required this.scores,
  });

  factory ZodiacSign.fromJson(Map<String, dynamic> j) => ZodiacSign(
        id: j['id'].toString(),
        name: j['name'].toString(),
        sanskrit: j['sanskrit'].toString(),
        dates: j['dates'].toString(),
        ruler: j['ruler'].toString(),
        luckyColor: j['lucky_color'].toString(),
        luckyNumber: (j['lucky_number'] as num).toInt(),
        daily: j['daily'].toString(),
        scores: Map<String, int>.from(
          (j['scores'] as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        ),
      );
}

class ChartHouse {
  final int house;
  final int signNumber;
  final List<String> planets;

  const ChartHouse({
    required this.house,
    required this.signNumber,
    required this.planets,
  });

  factory ChartHouse.fromJson(Map<String, dynamic> j) => ChartHouse(
        house: (j['house'] as num).toInt(),
        signNumber: (j['signNumber'] as num).toInt(),
        planets: List<String>.from(j['planets'] ?? []),
      );
}

class KundliRecord {
  final int id;
  final String name;
  final String gender;
  final String dob;
  final String tob;
  final String pob;
  final String lagnaSign;
  final String moonSign;
  final String nakshatra;
  final List<ChartHouse> lagnaHouses;
  final List<ChartHouse> navamsaHouses;
  final List<Map<String, dynamic>> planets;
  final List<Map<String, dynamic>> dashas;

  const KundliRecord({
    required this.id,
    required this.name,
    required this.gender,
    required this.dob,
    required this.tob,
    required this.pob,
    required this.lagnaSign,
    required this.moonSign,
    required this.nakshatra,
    required this.lagnaHouses,
    required this.navamsaHouses,
    required this.planets,
    required this.dashas,
  });

  factory KundliRecord.fromJson(Map<String, dynamic> j) => KundliRecord(
        id: (j['id'] as num?)?.toInt() ?? 1,
        name: j['name'].toString(),
        gender: j['gender'].toString(),
        dob: j['dob'].toString(),
        tob: j['tob'].toString(),
        pob: j['pob'].toString(),
        lagnaSign: j['lagna_sign'].toString(),
        moonSign: j['moon_sign'].toString(),
        nakshatra: j['nakshatra'].toString(),
        lagnaHouses: (j['lagna_houses'] as List)
            .map((e) => ChartHouse.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        navamsaHouses: (j['navamsa_houses'] as List)
            .map((e) => ChartHouse.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        planets: (j['planets'] as List).map((e) => Map<String, dynamic>.from(e)).toList(),
        dashas: (j['dashas'] as List).map((e) => Map<String, dynamic>.from(e)).toList(),
      );
}

class WalletTransaction {
  final String txnId;
  final String title;
  final String subtitle;
  final int amount;
  final String type;
  final String status;
  final String method;
  final String date;

  const WalletTransaction({
    required this.txnId,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.status,
    required this.method,
    required this.date,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> j) => WalletTransaction(
        txnId: j['txn_id']?.toString() ?? 'TXN0001',
        title: j['title']?.toString() ?? '',
        subtitle: j['subtitle']?.toString() ?? '',
        amount: (j['amount'] as num?)?.toInt() ?? 0,
        type: j['type']?.toString() ?? 'credit',
        status: j['status']?.toString() ?? 'Success',
        method: j['method']?.toString() ?? 'UPI',
        date: j['created_at']?.toString().split('T').first ?? 'Today',
      );
}

class BookingRecord {
  final int id;
  final String bookingCode;
  final int astrologerId;
  final String astrologerName;
  final String mode;
  final String date;
  final String slot;
  final int price;
  final String status;

  const BookingRecord({
    required this.id,
    required this.bookingCode,
    required this.astrologerId,
    required this.astrologerName,
    required this.mode,
    required this.date,
    required this.slot,
    required this.price,
    required this.status,
  });

  factory BookingRecord.fromJson(Map<String, dynamic> j) => BookingRecord(
        id: (j['id'] as num?)?.toInt() ?? 1,
        bookingCode: j['booking_code']?.toString() ?? 'BK-1001',
        astrologerId: (j['astrologer_id'] as num?)?.toInt() ?? 1,
        astrologerName: (j['astrologer'] as Map?)?['name']?.toString() ??
            j['astrologer_name']?.toString() ??
            'Acharya',
        mode: j['mode']?.toString() ?? 'Video',
        date: j['date']?.toString() ?? '',
        slot: j['slot']?.toString() ?? '',
        price: (j['price'] as num?)?.toInt() ?? 0,
        status: j['status']?.toString() ?? 'Upcoming',
      );

  BookingRecord copyWith({String? status}) => BookingRecord(
        id: id,
        bookingCode: bookingCode,
        astrologerId: astrologerId,
        astrologerName: astrologerName,
        mode: mode,
        date: date,
        slot: slot,
        price: price,
        status: status ?? this.status,
      );
}

class ConsultationMessageItem {
  final int id;
  final String senderRole;
  final String messageType;
  final String body;
  final String? attachmentName;
  final String? attachmentUrl;
  final int? durationSecs;
  final String? readAt;
  final String timeLabel;

  const ConsultationMessageItem({
    required this.id,
    required this.senderRole,
    required this.messageType,
    required this.body,
    this.attachmentName,
    this.attachmentUrl,
    this.durationSecs,
    this.readAt,
    this.timeLabel = 'Now',
  });

  factory ConsultationMessageItem.fromJson(Map<String, dynamic> j) {
    final createdRaw = j['created_at']?.toString();
    var timeLabel = j['time']?.toString() ?? 'Now';
    if (createdRaw != null && createdRaw.contains('T')) {
      final hhmm = createdRaw.split('T').last;
      if (hhmm.length >= 5) timeLabel = hhmm.substring(0, 5);
    }
    return ConsultationMessageItem(
      id: (j['id'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      senderRole: j['sender_role']?.toString() ?? j['sender']?.toString() ?? 'user',
      messageType: j['message_type']?.toString() ?? j['type']?.toString() ?? 'text',
      body: j['body']?.toString() ?? j['text']?.toString() ?? '',
      attachmentName: j['attachment_name']?.toString(),
      attachmentUrl: j['attachment_url']?.toString(),
      durationSecs: (j['duration_secs'] as num?)?.toInt(),
      readAt: j['read_at']?.toString(),
      timeLabel: timeLabel,
    );
  }
}

class ConsultationRecord {
  final int id;
  final int astrologerId;
  final String astrologerName;
  final String mode;
  final int durationMins;
  final int cost;
  final int ratePerMin;
  final String status;
  final String callState;
  final String lastMessage;
  final int unreadCount;
  final bool astroTyping;
  final bool userTyping;
  final String? endReason;
  final String timeLabel;
  final Map<String, dynamic>? seekerProfile;
  final List<Map<String, dynamic>> messages;
  final List<ConsultationMessageItem> structuredMessages;

  const ConsultationRecord({
    required this.id,
    required this.astrologerId,
    required this.astrologerName,
    required this.mode,
    required this.durationMins,
    required this.cost,
    this.ratePerMin = 20,
    required this.status,
    this.callState = 'connected',
    required this.lastMessage,
    this.unreadCount = 0,
    this.astroTyping = false,
    this.userTyping = false,
    this.endReason,
    this.timeLabel = 'Just now',
    this.seekerProfile,
    required this.messages,
    this.structuredMessages = const [],
  });

  factory ConsultationRecord.fromJson(Map<String, dynamic> j) {
    final structured = (j['structured_messages'] as List? ?? j['structuredMessages'] as List? ?? [])
        .map((e) => ConsultationMessageItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final legacy = (j['messages'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final effectiveStructured = structured.isNotEmpty
        ? structured
        : legacy.map((e) => ConsultationMessageItem.fromJson(e)).toList();

    final updatedRaw = j['updated_at']?.toString();
    var timeLabel = 'Recent';
    if (updatedRaw != null && updatedRaw.contains('T')) {
      final hhmm = updatedRaw.split('T').last;
      if (hhmm.length >= 5) timeLabel = hhmm.substring(0, 5);
    }

    return ConsultationRecord(
      id: (j['id'] as num?)?.toInt() ?? 1,
      astrologerId: (j['astrologer_id'] as num?)?.toInt() ?? 1,
      astrologerName: (j['astrologer'] as Map?)?['name']?.toString() ??
          j['astrologer_name']?.toString() ??
          'Acharya',
      mode: j['mode']?.toString() ?? 'chat',
      durationMins: (j['duration_mins'] as num?)?.toInt() ?? 1,
      cost: (j['cost'] as num?)?.toInt() ?? 0,
      ratePerMin: (j['rate_per_min'] as num?)?.toInt() ?? 20,
      status: j['status']?.toString() ?? 'Completed',
      callState: j['call_state']?.toString() ?? 'connected',
      lastMessage: j['last_message']?.toString() ?? '',
      unreadCount: (j['unread_user_count'] as num?)?.toInt() ?? 0,
      astroTyping: j['astro_typing'] == true || j['astro_typing'] == 1,
      userTyping: j['user_typing'] == true || j['user_typing'] == 1,
      endReason: j['end_reason']?.toString(),
      timeLabel: timeLabel,
      seekerProfile: j['user'] is Map ? Map<String, dynamic>.from(j['user']) : null,
      messages: legacy,
      structuredMessages: effectiveStructured,
    );
  }
}

class BlogPost {
  final int id;
  final String title;
  final String excerpt;
  final String author;
  final int views;
  final int readMins;
  final String category;
  final String date;
  final List<Map<String, dynamic>> sections;

  const BlogPost({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.author,
    required this.views,
    required this.readMins,
    required this.category,
    required this.date,
    required this.sections,
  });

  factory BlogPost.fromJson(Map<String, dynamic> j) => BlogPost(
        id: (j['id'] as num?)?.toInt() ?? 1,
        title: j['title'].toString(),
        excerpt: j['excerpt'].toString(),
        author: j['author'].toString(),
        views: (j['views'] as num?)?.toInt() ?? 100,
        readMins: (j['read_mins'] as num?)?.toInt() ?? 4,
        category: j['category'].toString(),
        date: j['published_label']?.toString() ?? '26 Dec 2026',
        sections: (j['sections'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e))
            .toList(),
      );
}

class MallItem {
  final int id;
  final String title;
  final String category;
  final String subtitle;
  final int price;
  final int originalPrice;
  final String durationOrSpec;
  final String? badge;

  const MallItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.price,
    required this.originalPrice,
    required this.durationOrSpec,
    this.badge,
  });

  factory MallItem.fromJson(Map<String, dynamic> j) => MallItem(
        id: (j['id'] as num?)?.toInt() ?? 1,
        title: j['title'].toString(),
        category: j['category'].toString(),
        subtitle: j['subtitle'].toString(),
        price: (j['price'] as num).toInt(),
        originalPrice: (j['original_price'] as num).toInt(),
        durationOrSpec: j['duration_or_spec'].toString(),
        badge: j['badge']?.toString(),
      );
}

class MallOrder {
  final String orderCode;
  final String title;
  final String category;
  final int amount;
  final String status;

  const MallOrder({
    required this.orderCode,
    required this.title,
    required this.category,
    required this.amount,
    required this.status,
  });

  factory MallOrder.fromJson(Map<String, dynamic> j) => MallOrder(
        orderCode: j['order_code']?.toString() ?? 'ORD-1001',
        title: j['title']?.toString() ?? '',
        category: j['category']?.toString() ?? 'Astromall',
        amount: (j['amount'] as num?)?.toInt() ?? 0,
        status: j['status']?.toString() ?? 'Confirmed',
      );
}

class AskedQuestion {
  final String category;
  final String question;
  final String status;
  final String? answer;

  const AskedQuestion({
    required this.category,
    required this.question,
    required this.status,
    this.answer,
  });

  factory AskedQuestion.fromJson(Map<String, dynamic> j) => AskedQuestion(
        category: j['category'].toString(),
        question: j['question'].toString(),
        status: j['status'].toString(),
        answer: j['answer']?.toString(),
      );
}

class NotificationItem {
  final int id;
  final String title;
  final String body;
  final String type;
  final bool unread;
  final String timeLabel;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.unread,
    required this.timeLabel,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> j) => NotificationItem(
        id: (j['id'] as num?)?.toInt() ?? 1,
        title: j['title'].toString(),
        body: j['body'].toString(),
        type: j['type'].toString(),
        unread: j['unread'] == true || j['unread'] == 1,
        timeLabel: j['time_label']?.toString() ?? 'Just now',
      );

  NotificationItem copyWith({bool? unread}) => NotificationItem(
        id: id,
        title: title,
        body: body,
        type: type,
        unread: unread ?? this.unread,
        timeLabel: timeLabel,
      );
}

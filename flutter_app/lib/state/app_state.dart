import 'package:flutter/material.dart';
import 'package:swami_astro/data/seed_data.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/services/api_client.dart';
import 'package:swami_astro/services/rtc_consultation_service.dart';
import 'package:swami_astro/theme/app_theme.dart';

class AppState extends ChangeNotifier {
  final ApiClient api;
  final RtcConsultationService rtc;

  AppState({ApiClient? apiClient, RtcConsultationService? rtcService})
      : api = apiClient ?? ApiClient(),
        rtc = rtcService ?? RtcConsultationService(api: apiClient ?? ApiClient());

  bool isAuthenticated = false;
  bool backendConnected = false;
  String pendingPhone = '9876543210';
  String selectedSignId = 'leo';

  UserProfile user = const UserProfile(
    name: 'Aarav Sharma',
    phone: '+91 9876543210',
    email: 'aarav.sharma@swamiastro.in',
    gender: 'Male',
    dob: '14 Aug 1996',
    tob: '07:45 AM',
    pob: 'Jaipur, Rajasthan',
    rashiId: 'leo',
    language: 'en',
    themeColor: '#F57C00',
    walletBalance: 450,
    hasDailyPass: false,
  );

  Color accentColor = AppColors.primary;
  ThemePalette get palette => ThemePalette.fromColor(accentColor);

  List<Astrologer> astrologers = List.from(SeedData.astrologers);
  List<ZodiacSign> horoscopes = List.from(SeedData.horoscopes);
  Map<String, dynamic> panchang = Map.from(SeedData.panchang);
  List<BlogPost> blogs = List.from(SeedData.blogs);
  List<MallItem> mallItems = List.from(SeedData.mallItems);
  List<int> savedAstrologerIds = [1, 2];

  List<KundliRecord> kundlis = [
    SeedData.buildKundli(1, 'Aarav Sharma', 'Male', '14 Aug 1996', '07:45 AM', 'Jaipur, Rajasthan'),
    SeedData.buildKundli(2, 'Ananya Sharma', 'Female', '22 Nov 1998', '04:20 PM', 'Pune, Maharashtra'),
  ];
  int activeKundliId = 1;

  List<WalletTransaction> transactions = [
    const WalletTransaction(
      txnId: 'TXN98241',
      title: 'Wallet Recharge',
      subtitle: 'UPI • Google Pay (+ ₹75 Bonus)',
      amount: 575,
      type: 'credit',
      status: 'Success',
      method: 'UPI',
      date: '25 Dec 2026',
    ),
    const WalletTransaction(
      txnId: 'TXN98190',
      title: 'Chat • Acharya Raghavendra',
      subtitle: '6 mins @ ₹28/min',
      amount: 168,
      type: 'debit',
      status: 'Success',
      method: 'Wallet',
      date: '23 Dec 2026',
    ),
  ];

  List<ConsultationRecord> consultations = [
    const ConsultationRecord(
      id: 1,
      astrologerId: 1,
      astrologerName: 'Acharya Raghavendra Shastri',
      mode: 'chat',
      durationMins: 6,
      cost: 168,
      status: 'Completed',
      lastMessage: 'Shubham Bhavatu! Your Guru-Shani Antardasha supports the April transition.',
      messages: [
        {'sender': 'astro', 'text': 'Namaste Aarav! Your Guru-Shani Antardasha supports the April transition.', 'time': '10:15 AM'},
      ],
    ),
  ];

  List<BookingRecord> bookings = [
    const BookingRecord(
      id: 1,
      bookingCode: 'BK-4021',
      astrologerId: 2,
      astrologerName: 'Dr. Meenakshi Iyer',
      mode: 'Video',
      date: '29 Dec 2026',
      slot: '06:30 PM',
      price: 750,
      status: 'Upcoming',
    ),
  ];

  List<MallOrder> mallOrders = [];
  List<AskedQuestion> askedQuestions = [
    const AskedQuestion(
      category: 'Career & Job',
      question: 'Will switching to a product leadership role in Q2 2027 be favorable?',
      status: 'Answered',
      answer: 'Jupiter transiting your 11th house supports a role upgrade between March and May 2027.',
    ),
  ];

  List<NotificationItem> notifications = [
    const NotificationItem(
      id: 1,
      title: 'Your Daily Leo Horoscope is Ready',
      body: 'Surya illuminates your 10th house today. Check your lucky colour & Abhijit Muhurat.',
      type: 'horoscope',
      unread: true,
      timeLabel: '15m ago',
    ),
    const NotificationItem(
      id: 2,
      title: 'Acharya Raghavendra is Live Now',
      body: '418 seekers watching “2027 Saturn Transit & Career Breakthroughs”.',
      type: 'live',
      unread: true,
      timeLabel: '1h ago',
    ),
  ];

  int get unreadCount => notifications.where((n) => n.unread).length;

  Map<String, String> get currentLangInfo =>
      SeedData.languages.firstWhere((l) => l['code'] == user.language, orElse: () => SeedData.languages.first);

  void setAccentColor(Color color, String hex) {
    accentColor = color;
    user = user.copyWith(themeColor: hex);
    api.put('/profile', {'theme_color': hex});
    notifyListeners();
  }

  void setLanguage(String code) {
    user = user.copyWith(language: code);
    api.put('/profile', {'language': code});
    notifyListeners();
  }

  void setSelectedSign(String id) {
    selectedSignId = id;
    notifyListeners();
  }

  String _extractApiError(Map<String, dynamic>? res, String fallback) {
    if (res == null) {
      return 'Unable to connect to Swami Astro server. Please check your internet or local API.';
    }
    if (res['errors'] is Map && (res['errors'] as Map).isNotEmpty) {
      final firstVal = (res['errors'] as Map).values.first;
      if (firstVal is List && firstVal.isNotEmpty) {
        return firstVal.first.toString();
      }
      if (firstVal != null) return firstVal.toString();
    }
    final msg = res['message']?.toString();
    if (msg != null && msg.trim().isNotEmpty) return msg;
    return fallback;
  }

  bool _isSuccessResponse(Map<String, dynamic>? res) {
    if (res == null) return false;
    final status = res['_statusCode'];
    if (status is int && (status < 200 || status >= 300)) return false;
    return res['success'] == true;
  }

  Future<({bool success, String message})> sendOtp(String phone) async {
    pendingPhone = phone;
    final res = await api.post('/auth/send-otp', {'phone': phone});
    if (!_isSuccessResponse(res)) {
      backendConnected = res != null;
      notifyListeners();
      return (success: false, message: _extractApiError(res, 'Could not send OTP. Please try again.'));
    }
    backendConnected = true;
    notifyListeners();
    return (
      success: true,
      message: res!['message']?.toString() ?? 'OTP sent successfully',
    );
  }

  Future<String?> verifyOtp(String otp) async {
    final res = await api.post('/auth/verify-otp', {'phone': pendingPhone, 'otp': otp});
    if (!_isSuccessResponse(res)) {
      backendConnected = res != null;
      notifyListeners();
      return _extractApiError(res, 'Invalid OTP entered. Use 1234 for demo verification.');
    }
    backendConnected = true;
    api.token = res!['token']?.toString();
    if (res['user'] is Map) {
      user = UserProfile.fromJson(Map<String, dynamic>.from(res['user']));
    }
    isAuthenticated = true;
    await syncFromBackend();
    notifyListeners();
    return null;
  }

  Future<String?> loginWithPassword({
    required String phone,
    required String password,
  }) async {
    final res = await api.post('/auth/login', {
      'phone': phone,
      'password': password,
    });
    if (!_isSuccessResponse(res)) {
      backendConnected = res != null;
      notifyListeners();
      return _extractApiError(res, 'Invalid mobile number or password.');
    }
    backendConnected = true;
    api.token = res!['token']?.toString();
    if (res['user'] is Map) {
      user = UserProfile.fromJson(Map<String, dynamic>.from(res['user']));
    }
    isAuthenticated = true;
    await syncFromBackend();
    notifyListeners();
    return null;
  }

  Future<String?> registerUser({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String gender,
    required String dob,
    required String pob,
  }) async {
    final res = await api.post('/auth/register', {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'gender': gender,
      'dob': dob,
      'pob': pob,
    });
    if (!_isSuccessResponse(res)) {
      backendConnected = res != null;
      notifyListeners();
      return _extractApiError(res, 'Could not create your account. Please verify your details.');
    }
    backendConnected = true;
    api.token = res!['token']?.toString();
    if (res['user'] is Map) {
      user = UserProfile.fromJson(Map<String, dynamic>.from(res['user']));
    }
    isAuthenticated = true;
    await syncFromBackend();
    notifyListeners();
    return null;
  }

  Future<({bool success, String message})> forgotPassword(String email) async {
    final res = await api.post('/auth/forgot-password', {'email': email});
    if (!_isSuccessResponse(res)) {
      backendConnected = res != null;
      notifyListeners();
      return (
        success: false,
        message: _extractApiError(res, 'Could not send reset link. Please try again.'),
      );
    }
    backendConnected = true;
    notifyListeners();
    return (
      success: true,
      message: res!['message']?.toString() ?? 'Email has been sent Successful',
    );
  }

  Future<String?> loginInstantDemo() async {
    final otpRes = await sendOtp('9876543210');
    if (!otpRes.success) return otpRes.message;
    return verifyOtp('1234');
  }

  Future<void> syncFromBackend() async {
    final home = await api.get('/home');
    if (home == null || home['success'] != true) return;
    backendConnected = true;

    if (home['user'] is Map) {
      user = UserProfile.fromJson(Map<String, dynamic>.from(home['user']));
    }
    if (home['featured_astrologers'] is List) {
      final list = (home['featured_astrologers'] as List)
          .map((e) => Astrologer.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (list.isNotEmpty) astrologers = list;
    }
    if (home['saved_astrologer_ids'] is List) {
      savedAstrologerIds = (home['saved_astrologer_ids'] as List)
          .map((e) => (e as num).toInt())
          .toList();
    }
    if (home['blogs'] is List) {
      final b = (home['blogs'] as List)
          .map((e) => BlogPost.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (b.isNotEmpty) blogs = b;
    }
    if (home['astromall'] is List) {
      final m = (home['astromall'] as List)
          .map((e) => MallItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (m.isNotEmpty) mallItems = m;
    }

    final walletRes = await api.get('/wallet');
    if (walletRes != null && walletRes['transactions'] is List) {
      transactions = (walletRes['transactions'] as List)
          .map((e) => WalletTransaction.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    final kundliRes = await api.get('/kundlis');
    if (kundliRes != null && kundliRes['kundlis'] is List) {
      final k = (kundliRes['kundlis'] as List)
          .map((e) => KundliRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (k.isNotEmpty) {
        kundlis = k;
        activeKundliId = k.first.id;
      }
    }
    final bookRes = await api.get('/bookings');
    if (bookRes != null && bookRes['bookings'] is List) {
      bookings = (bookRes['bookings'] as List)
          .map((e) => BookingRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    final conRes = await api.get('/consultations');
    if (conRes != null && conRes['consultations'] is List) {
      consultations = (conRes['consultations'] as List)
          .map((e) => ConsultationRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await api.post('/auth/logout', {});
    api.token = null;
    isAuthenticated = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String gender,
    required String dob,
    required String tob,
    required String pob,
  }) async {
    user = user.copyWith(name: name, email: email, gender: gender, dob: dob, tob: tob, pob: pob);
    await api.put('/profile', {
      'name': name,
      'email': email,
      'gender': gender,
      'dob': dob,
      'tob': tob,
      'pob': pob,
    });
    notifyListeners();
  }

  void toggleSaveAstrologer(int id) {
    if (savedAstrologerIds.contains(id)) {
      savedAstrologerIds.remove(id);
    } else {
      savedAstrologerIds.add(id);
    }
    api.post('/astrologers/$id/toggle-save', {});
    notifyListeners();
  }

  Future<KundliRecord> createKundli({
    required String name,
    required String gender,
    required String dob,
    required String tob,
    required String pob,
  }) async {
    final res = await api.post('/kundlis', {
      'name': name,
      'gender': gender,
      'dob': dob,
      'tob': tob,
      'pob': pob,
    });
    late KundliRecord created;
    if (res != null && res['success'] == true && res['kundli'] is Map) {
      created = KundliRecord.fromJson(Map<String, dynamic>.from(res['kundli']));
    } else {
      created = SeedData.buildKundli(DateTime.now().millisecondsSinceEpoch, name, gender, dob, tob, pob);
    }
    kundlis.insert(0, created);
    activeKundliId = created.id;
    notifyListeners();
    return created;
  }

  Future<Map<String, dynamic>> rechargeWallet({
    required int amount,
    required int bonus,
    required String method,
    bool simulateFailure = false,
  }) async {
    final res = await api.post('/wallet/recharge', {
      'amount': amount,
      'bonus': bonus,
      'method': method,
      'simulate_failure': simulateFailure,
    });
    if (simulateFailure) {
      final txnId = (res?['transaction'] as Map?)?['txn_id']?.toString() ?? 'TXN${DateTime.now().millisecond + 10000}';
      transactions.insert(
        0,
        WalletTransaction(
          txnId: txnId,
          title: 'Recharge Attempt Failed',
          subtitle: '$method • Bank server timed out',
          amount: amount,
          type: 'credit',
          status: 'Failed',
          method: method,
          date: 'Just now',
        ),
      );
      notifyListeners();
      return {'success': false, 'amount': amount, 'bonus': 0, 'method': method, 'txnId': txnId, 'reason': 'Bank server timed out'};
    }

    final total = amount + bonus;
    final txnId = (res?['transaction'] as Map?)?['txn_id']?.toString() ?? 'TXN${DateTime.now().millisecond + 20000}';
    user = user.copyWith(walletBalance: user.walletBalance + total);
    transactions.insert(
      0,
      WalletTransaction(
        txnId: txnId,
        title: 'Wallet Recharge',
        subtitle: bonus > 0 ? '$method (+ ₹$bonus Bonus)' : method,
        amount: total,
        type: 'credit',
        status: 'Success',
        method: method,
        date: 'Just now',
      ),
    );
    notifyListeners();
    return {'success': true, 'amount': amount, 'bonus': bonus, 'method': method, 'txnId': txnId};
  }

  bool deductWallet(int amount, String title, String subtitle) {
    if (user.walletBalance < amount) return false;
    user = user.copyWith(walletBalance: user.walletBalance - amount);
    transactions.insert(
      0,
      WalletTransaction(
        txnId: 'TXN${DateTime.now().millisecond + 30000}',
        title: title,
        subtitle: subtitle,
        amount: amount,
        type: 'debit',
        status: 'Success',
        method: 'Wallet',
        date: 'Just now',
      ),
    );
    notifyListeners();
    return true;
  }

  Future<BookingRecord?> bookAppointment({
    required Astrologer astro,
    required String mode,
    required String date,
    required String slot,
    required int durationMins,
  }) async {
    final rate = mode == 'Video' ? astro.videoPricePerMin : astro.pricePerMin;
    final price = rate * durationMins;
    if (!deductWallet(price, 'Appointment • ${astro.name}', '$mode ($durationMins mins) on $date')) {
      return null;
    }
    await api.post('/bookings', {
      'astrologer_id': astro.id,
      'mode': mode,
      'date': date,
      'slot': slot,
      'duration_mins': durationMins,
    });
    final rec = BookingRecord(
      id: DateTime.now().millisecondsSinceEpoch,
      bookingCode: 'BK-${1000 + (DateTime.now().millisecond % 8999)}',
      astrologerId: astro.id,
      astrologerName: astro.name,
      mode: mode,
      date: date,
      slot: slot,
      price: price,
      status: 'Upcoming',
    );
    bookings.insert(0, rec);
    notifyListeners();
    return rec;
  }

  void cancelBooking(int id) {
    bookings = bookings.map((b) => b.id == id ? b.copyWith(status: 'Cancelled') : b).toList();
    api.post('/bookings/$id/cancel', {});
    notifyListeners();
  }

  void recordConsultation(ConsultationRecord rec) {
    upsertConsultation(rec);
  }

  void upsertConsultation(ConsultationRecord rec) {
    final idx = consultations.indexWhere((c) => c.id == rec.id);
    if (idx >= 0) {
      consultations[idx] = rec;
    } else {
      consultations.insert(0, rec);
    }
    notifyListeners();
  }

  void setWalletBalance(int balance) {
    user = user.copyWith(walletBalance: balance);
    notifyListeners();
  }

  Future<void> refreshConsultations() async {
    final conRes = await api.get('/consultations');
    if (conRes != null && conRes['consultations'] is List) {
      consultations = (conRes['consultations'] as List)
          .map((e) => ConsultationRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      notifyListeners();
    }
  }

  bool placeMallOrder(MallItem item) {
    final cat = item.category == 'Pooja' ? 'Pooja' : 'Astromall';
    if (!deductWallet(item.price, '$cat • ${item.title}', 'Swami Astro Order')) return false;
    api.post('/astromall/order', {'mall_item_id': item.id});
    mallOrders.insert(
      0,
      MallOrder(
        orderCode: 'ORD-${1000 + (DateTime.now().millisecond % 8999)}',
        title: item.title,
        category: cat,
        amount: item.price,
        status: cat == 'Pooja' ? 'Scheduled' : 'Confirmed',
      ),
    );
    notifyListeners();
    return true;
  }

  bool activateDailyPass(bool quarterly) {
    final price = quarterly ? 499 : 199;
    final title = quarterly ? 'Quarterly Seeker Pass' : 'Monthly Daily Pass';
    if (!deductWallet(price, 'Membership • $title', 'Daily Pass')) return false;
    api.post('/membership/activate', {'plan': quarterly ? 'quarterly' : 'monthly'});
    user = user.copyWith(hasDailyPass: true);
    mallOrders.insert(
      0,
      MallOrder(orderCode: 'ORD-${DateTime.now().millisecond + 4000}', title: title, category: 'Membership', amount: price, status: 'Confirmed'),
    );
    notifyListeners();
    return true;
  }

  bool submitQuestion(String category, String question) {
    if (!deductWallet(99, 'Ask a Question • Prashna', category)) return false;
    api.post('/questions', {'category': category, 'question': question});
    askedQuestions.insert(
      0,
      AskedQuestion(
        category: category,
        question: question,
        status: 'Under Review',
        answer: 'Assigned to Acharya Raghavendra Shastri. Written Prashna analysis arrives within 2 hours.',
      ),
    );
    notifyListeners();
    return true;
  }

  void markAllNotificationsRead() {
    notifications = notifications.map((n) => n.copyWith(unread: false)).toList();
    api.post('/notifications/read-all', {});
    notifyListeners();
  }

  Future<void> submitReview(int rating, String comment) async {
    await api.post('/reviews', {'rating': rating, 'comment': comment});
  }

  Future<void> submitSupportTicket(String subject, String message) async {
    await api.post('/support-tickets', {'subject': subject, 'message': message});
  }
}

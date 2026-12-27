import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/main.dart';
import 'package:swami_astro_acharya/models/astrologer_models.dart';
import 'package:swami_astro_acharya/screens/consultation_screens.dart';
import 'package:swami_astro_acharya/services/api_client.dart';
import 'package:swami_astro_acharya/services/astrologer_rtc_service.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';

class _FakeRtcBridge extends AstrologerRtcBridge {
  MediaPermissionStatus permissionStatus;
  bool micMuted = false;
  bool speakerOn = false;

  _FakeRtcBridge({
    this.permissionStatus = const MediaPermissionStatus(
      granted: true,
      microphone: true,
      camera: true,
    ),
  });

  @override
  Future<MediaPermissionStatus> requestPermissions({required bool video}) async {
    return permissionStatus;
  }

  @override
  Future<void> setMicrophoneMuted(bool muted) async {
    micMuted = muted;
  }

  @override
  Future<void> setSpeakerphone(bool enabled) async {
    speakerOn = enabled;
  }

  @override
  Future<bool> hasInternet() async => true;
}

MockClient _buildBackendMockClient({
  String verificationStatus = 'approved',
  bool simulateRingingCall = true,
  bool rejectLogin = false,
}) {
  var availability = 'online';
  var online = true;
  var available = true;
  var statusText = 'Online';
  var callState = simulateRingingCall ? 'ringing' : 'ended';
  var callStatus = simulateRingingCall ? 'Ringing' : 'Completed';
  var availableBalance = 285;
  final payouts = <Map<String, dynamic>>[];

  Map<String, dynamic> astroJson() => {
        'id': 21,
        'user_id': 2,
        'name': 'Acharya Meera Sharma',
        'title': 'Vedic Astrology Expert',
        'city': 'Varanasi, Uttar Pradesh',
        'experience_years': 12,
        'specializations': ['Vedic Astrology', 'Kundli Matching'],
        'languages': ['Hindi', 'English'],
        'rating': 4.9,
        'reviews_count': 1840,
        'consultations_count': 9200,
        'price_per_min': 30,
        'call_rate_per_minute': 40,
        'video_price_per_min': 55,
        'commission_rate': 25,
        'online': online,
        'is_available': available,
        'availability_state': availability,
        'status_text': statusText,
        'verified': verificationStatus == 'approved',
        'verification_status': verificationStatus,
        'verification_note': 'Application status: $verificationStatus',
        'bio': 'Vedic astrologer specializing in career and relationships.',
        'gov_id_number': 'AADHAAR-8841-2201',
        'pan_number': 'ABCDE1234F',
        'bank_account_name': 'Meera Sharma',
        'bank_account_number': '50100489214521',
        'bank_ifsc': 'SBIN0001234',
        'push_notifications': true,
        'call_alerts': true,
        'chat_alerts': true,
      };

  Map<String, dynamic> sampleSession({String mode = 'call'}) => {
        'id': 501,
        'user_id': 1,
        'astrologer_id': 21,
        'mode': mode,
        'status': callStatus,
        'call_state': callState,
        'duration_mins': 2,
        'cost': 80,
        'rate_per_min': 40,
        'last_message': 'Seeking career muhurat guidance',
        'user_typing': false,
        'unread_astro_count': 1,
        'user': {
          'id': 1,
          'name': 'Aarav Sharma',
          'gender': 'Male',
          'dob': '14 Aug 1996',
          'tob': '07:45 AM',
          'pob': 'Jaipur, Rajasthan',
          'rashi_id': 'leo',
          'wallet_balance': 450,
        },
        'structured_messages': [
          {
            'id': 1,
            'sender_role': 'user',
            'message_type': 'text',
            'body': 'Namaste Acharya ji, please check my 10th house.',
            'created_at': '2026-12-27T10:15:00Z',
          },
        ],
      };

  return MockClient((http.Request request) async {
    final path = request.url.path;

    if (path.endsWith('/astrologer/auth/login')) {
      if (rejectLogin) {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Invalid credentials'}),
          401,
        );
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'token': 'test-acharya-token',
          'user': {'id': 2, 'role': 'astrologer', 'name': 'Acharya Meera Sharma'},
          'astrologer': astroJson(),
        }),
        200,
      );
    }

    if (path.endsWith('/astrologer/verification/resubmit')) {
      return http.Response(
        jsonEncode({'success': true, 'astrologer': astroJson()}),
        200,
      );
    }

    if (path.endsWith('/astrologer/availability')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      availability = body['availability_state'].toString();
      online = availability != 'offline';
      available = availability == 'online';
      statusText = availability == 'busy' ? 'Busy' : (online ? 'Online' : 'Offline');
      return http.Response(jsonEncode({'success': true, 'astrologer': astroJson()}), 200);
    }

    if (path.endsWith('/astrologer/dashboard')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'astrologer': astroJson(),
          'stats': {
            'today_earnings': 135,
            'total_earnings': availableBalance,
            'gross_earnings': 380,
            'commission_rate': 25,
            'total_consultations': 2,
            'total_minutes': 11,
            'average_rating': 4.9,
            'total_customers': 1,
            'incoming_requests': callState == 'ringing' ? 1 : 0,
          },
          'earnings_chart': {
            'daily': [
              {'label': 'Mon', 'amount': 120, 'count': 1},
              {'label': 'Tue', 'amount': 285, 'count': 2},
            ],
            'weekly': [
              {'label': 'W4', 'amount': 285, 'count': 2},
            ],
            'monthly': [
              {'label': 'Dec', 'amount': 285, 'count': 2},
            ],
          },
          'recent_customers': [
            {
              'user_id': 1,
              'name': 'Aarav Sharma',
              'sessions_count': 2,
              'total_minutes': 11,
              'last_seen_at': '2 mins ago',
              'net_earnings': 285,
            },
          ],
          'upcoming_bookings': [
            {
              'booking_code': 'BK-4021',
              'mode': 'Video',
              'date': '29 Dec 2026',
              'slot': '06:30 PM',
              'duration_mins': 15,
              'price': 825,
              'user': {'name': 'Aarav Sharma'},
            },
          ],
          'performance': {
            'completion_rate': 100,
            'avg_duration_mins': 5.5,
            'response_time_label': '< 12 sec',
            'repeat_customers_pct': 100,
          },
        }),
        200,
      );
    }

    if (path.endsWith('/astrologer/consultations')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'astrologer': astroJson(),
          'consultations': [sampleSession(mode: 'call')],
        }),
        200,
      );
    }

    if (path.contains('/astrologer/consultations/') && path.endsWith('/accept')) {
      callState = 'connected';
      callStatus = 'Active';
      return http.Response(
        jsonEncode({'success': true, 'consultation': sampleSession(mode: 'call')}),
        200,
      );
    }

    if (path.contains('/astrologer/consultations/') && path.endsWith('/end')) {
      callState = 'ended';
      callStatus = 'Completed';
      return http.Response(
        jsonEncode({'success': true, 'consultation': sampleSession(mode: 'call')}),
        200,
      );
    }

    if (path.contains('/consultations/') && path.endsWith('/sync')) {
      return http.Response(
        jsonEncode({'success': true, 'consultation': sampleSession(mode: 'call'), 'signals': []}),
        200,
      );
    }

    if (path.endsWith('/rtc/config')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'ice_servers': [
            {'urls': 'stun:stun.l.google.com:19302'},
          ],
        }),
        200,
      );
    }

    if (path.contains('/consultations/') && path.endsWith('/signal')) {
      return http.Response(jsonEncode({'success': true}), 201);
    }

    if (path.endsWith('/astrologer/customers')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'customers': [
            {
              'user_id': 1,
              'name': 'Aarav Sharma',
              'gender': 'Male',
              'dob': '14 Aug 1996',
              'tob': '07:45 AM',
              'pob': 'Jaipur, Rajasthan',
              'rashi_id': 'leo',
              'total_consultations': 2,
              'chat_count': 1,
              'call_count': 1,
              'video_count': 0,
              'total_minutes': 11,
              'net_earned': 285,
              'history': [],
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/astrologer/earnings')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'summary': {
            'today_earnings': 135,
            'weekly_earnings': 285,
            'monthly_earnings': 285,
            'total_gross_earnings': 380,
            'platform_commission': 95,
            'total_net_earnings': 285,
            'commission_rate': 25,
            'completed_consultations': 2,
            'pending_settlement': 0,
            'withdrawn_amount': 285 - availableBalance,
            'available_payout_balance': availableBalance,
          },
          'payouts': payouts,
          'consultation_ledger': [
            {
              'consultation_id': 1,
              'customer_name': 'Aarav Sharma',
              'mode': 'chat',
              'duration_mins': 6,
              'gross_amount': 180,
              'commission_amount': 45,
              'net_amount': 135,
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/astrologer/payouts')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final amt = (body['amount'] as num).toInt();
      availableBalance -= amt;
      payouts.add({
        'id': 10,
        'payout_code': 'PAY-MOCK01',
        'gross_amount': 267,
        'commission_amount': 67,
        'net_amount': amt,
        'bank_summary': 'Meera Sharma • ••••4521 (SBIN0001234)',
        'status': 'Processing',
      });
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Withdrawal request PAY-MOCK01 submitted.',
          'summary': {
            'today_earnings': 135,
            'weekly_earnings': 285,
            'monthly_earnings': 285,
            'total_gross_earnings': 380,
            'platform_commission': 95,
            'total_net_earnings': 285,
            'commission_rate': 25,
            'completed_consultations': 2,
            'pending_settlement': 0,
            'withdrawn_amount': amt,
            'available_payout_balance': availableBalance,
          },
          'payouts': payouts,
          'consultation_ledger': [],
        }),
        201,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.endsWith('/astrologer/analytics')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'overview': {
            'total_consultations': 2,
            'completed_consultations': 2,
            'average_rating': 4.9,
            'reviews_count': 1840,
            'today_net': 135,
            'weekly_net': 285,
            'monthly_net': 285,
          },
          'mode_breakdown': [
            {'mode': 'call', 'count': 1, 'minutes': 5, 'net_earnings': 150},
            {'mode': 'chat', 'count': 1, 'minutes': 6, 'net_earnings': 135},
          ],
          'cancellations': {'rejected': 0, 'missed': 0, 'insufficient_balance': 0},
          'rating_distribution': [
            {'stars': 5, 'count': 12},
          ],
        }),
        200,
      );
    }

    return http.Response(jsonEncode({'success': true}), 200);
  });
}

void main() {
  testWidgets('Splash transitions cleanly through 3 Onboarding slides and Login error state',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final client = ApiClient(
      initialBaseUrl: 'https://test.local/api/v1',
      httpClient: _buildBackendMockClient(rejectLogin: true),
    );
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: _FakeRtcBridge()),
    );

    await tester.pumpWidget(SwamiAstroAcharyaApp(testState: state));
    expect(find.text('ACHARYA PARTNER APP'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('VERIFIED ACHARYA NETWORK'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('REAL-TIME AVAILABILITY'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Acharya Partner\nLog In'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '9876540001');
    await tester.enterText(find.byType(TextFormField).last, 'wrongpass');
    await tester.tap(find.text('Log In to Acharya Desk'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid credentials'), findsOneWidget);
  });

  testWidgets('Unapproved Acharya sees KYC VerificationStatusScreen gate',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final client = ApiClient(
      initialBaseUrl: 'https://test.local/api/v1',
      httpClient: _buildBackendMockClient(verificationStatus: 'under_review'),
    );
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: _FakeRtcBridge()),
    );

    await state.loginWithPassword('9876540001', 'password123');
    await tester.pumpWidget(
      SwamiAstroAcharyaApp(testState: state, initialStage: AcharyaAuthStage.login),
    );
    await tester.pumpAndSettle();

    expect(find.text('Application Under Review'), findsOneWidget);
    expect(find.text('Resubmit KYC Documents'), findsOneWidget);
  });

  testWidgets(
      'Approved Acharya Dashboard, Availability Sync, Incoming Audio Call Accept & Payout flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeBridge = _FakeRtcBridge();
    final client = ApiClient(
      initialBaseUrl: 'https://test.local/api/v1',
      httpClient: _buildBackendMockClient(
        verificationStatus: 'approved',
        simulateRingingCall: true,
      ),
    );
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: fakeBridge),
    );

    await tester.pumpWidget(
      SwamiAstroAcharyaApp(testState: state, initialStage: AcharyaAuthStage.login),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In as Acharya Meera Sharma →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Namaste, Acharya Meera Sharma'), findsOneWidget);
    expect(find.text("Today's Earnings"), findsOneWidget);
    expect(find.text('Incoming Audio Call'), findsOneWidget);

    // Accept ringing call -> transitions to AstrologerAudioCallScreen
    await tester.tap(find.text('Accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Connected • HD Audio'), findsOneWidget);
    expect(find.text('Mute'), findsOneWidget);
    await tester.tap(find.text('Mute'));
    await tester.pump();
    expect(fakeBridge.micMuted, isTrue);

    await tester.tap(find.text('End Call'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    // Switch availability to Busy
    await tester.tap(find.widgetWithText(ChoiceChip, 'Busy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(state.profile?.availabilityState, 'busy');

    // Navigate through Bottom Navigation Tabs: Consultations -> Customers -> Earnings -> Profile
    await tester.tap(find.text('Consultations'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Consultations'), findsWidgets);

    await tester.tap(find.text('Customers'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Customers & Charts'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();
    expect(find.text('Available Payout Balance'), findsOneWidget);
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Payout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(
      state.earnings.availablePayoutBalance,
      0,
      reason: 'err=${state.lastError}, loading=${state.loading}, payouts=${state.earnings.payouts.length}',
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile, Experience & Consultation Pricing'), findsOneWidget);

    state.stopRealtimePolling();
  });

  testWidgets('Video Call permission denial banner & Live Chat Birth Details drawer render safely',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final deniedBridge = _FakeRtcBridge(
      permissionStatus: const MediaPermissionStatus(
        granted: false,
        microphone: false,
        camera: false,
      ),
    );
    final client = ApiClient(
      initialBaseUrl: 'https://test.local/api/v1',
      httpClient: _buildBackendMockClient(simulateRingingCall: false),
    );
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: deniedBridge),
    );

    const session = ConsultationSession(
      id: 501,
      userId: 1,
      astrologerId: 21,
      mode: 'video',
      status: 'Active',
      callState: 'connected',
      durationMins: 1,
      cost: 55,
      ratePerMin: 55,
      lastMessage: 'Video started',
      userTyping: false,
      unreadAstroCount: 0,
      customer: CustomerBrief(
        id: 1,
        name: 'Aarav Sharma',
        dob: '14 Aug 1996',
        tob: '07:45 AM',
        pob: 'Jaipur, Rajasthan',
        rashiId: 'leo',
      ),
      messages: [
        ConsultationMessageItem(
          id: 1,
          senderRole: 'user',
          messageType: 'text',
          body: 'Namaste Acharya ji!',
          isRead: false,
          timeLabel: '10:15',
        ),
      ],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AstrologerState>.value(
        value: state,
        child: const MaterialApp(
          home: AstrologerVideoCallScreen(initialSession: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Camera & Microphone permissions are required for two-way Video Consultations.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AstrologerState>.value(
        value: state,
        child: const MaterialApp(
          home: AstrologerChatScreen(initialSession: session),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.textContaining('Namaste Acharya ji'), findsOneWidget);
    await tester.tap(find.byTooltip('Customer Birth Details'));
    await tester.pump();
    expect(find.text('Authorized Seeker Birth Details'), findsOneWidget);
    expect(find.text('DOB: 14 Aug 1996'), findsOneWidget);
  });

  testWidgets('Super Admin login unlocks all Admin Control Center modules & KYC/RBAC workflows',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var kycStatus = 'under_review';
    var payoutStatus = 'Processing';
    final customRoles = <Map<String, dynamic>>[
      {
        'id': 1,
        'slug': 'super_admin',
        'name': 'Super Admin',
        'description': 'Full platform access',
        'is_system': true,
        'users_count': 1,
        'permissions': [
          {'id': 1, 'slug': 'admin.dashboard.view', 'name': 'View Admin Overview', 'group': 'analytics'},
        ],
      },
      {
        'id': 2,
        'slug': 'kyc_reviewer',
        'name': 'KYC Reviewer',
        'description': 'Review KYC',
        'is_system': true,
        'users_count': 1,
        'permissions': [
          {'id': 2, 'slug': 'astrologers.kyc.review', 'name': 'Review KYC', 'group': 'kyc'},
        ],
      },
    ];

    final adminClient = MockClient((http.Request req) async {
      final p = req.url.path;
      if (p.endsWith('/astrologer/auth/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'token': 'admin-tok',
            'user': {'id': 9, 'role': 'super_admin', 'name': 'Swami Super Admin', 'phone': '9000000001'},
            'astrologer': null,
            'roles': ['super_admin'],
            'permissions': [
              'admin.dashboard.view',
              'astrologers.kyc.review',
              'astrologers.manage',
              'payouts.manage',
              'users.manage',
              'consultations.monitor',
              'content.manage',
              'support.manage',
              'roles.manage',
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/overview')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'overview': {
              'total_users': 12,
              'total_astrologers': 22,
              'approved_astrologers': 21,
              'pending_kyc': kycStatus == 'under_review' ? 1 : 0,
              'online_astrologers': 16,
              'live_consultations': 1,
              'completed_consultations': 4,
              'gross_revenue': 2400,
              'platform_commission_revenue': 600,
              'pending_payout_count': payoutStatus == 'Processing' ? 1 : 0,
              'pending_payout_amount': payoutStatus == 'Processing' ? 200 : 0,
              'open_tickets': 1,
              'unanswered_questions': 1,
              'mall_orders_count': 3,
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/astrologers')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'astrologers': [
              {
                'id': 22,
                'name': 'Acharya Devraj',
                'title': 'Vedic Acharya',
                'city': 'Haridwar',
                'experience_years': 11,
                'specializations': ['Vedic Astrology'],
                'languages': ['Hindi'],
                'rating': 5.0,
                'reviews_count': 0,
                'consultations_count': 0,
                'price_per_min': 25,
                'call_rate_per_minute': 40,
                'video_price_per_min': 55,
                'commission_rate': 25,
                'online': false,
                'is_available': false,
                'availability_state': 'offline',
                'status_text': 'Offline',
                'verified': kycStatus == 'approved',
                'verification_status': kycStatus,
                'bio': 'Traditional scholar',
                'gov_id_number': 'AADHAAR-1122',
                'pan_number': 'XYZAB1234K',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/astrologers/22/verify')) {
        kycStatus = 'approved';
        return http.Response(
          jsonEncode({'success': true, 'message': 'Astrologer verification set to approved.'}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/payouts')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'payouts': [
              {
                'id': 10,
                'payout_code': 'PAY-ADM01',
                'net_amount': 200,
                'commission_amount': 67,
                'bank_summary': 'Meera • SBIN0001234',
                'status': payoutStatus,
                'astrologer': {'name': 'Acharya Meera Sharma'},
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/payouts/10/process')) {
        payoutStatus = 'Settled';
        return http.Response(
          jsonEncode({'success': true, 'message': 'Payout PAY-ADM01 marked as Settled.'}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/users')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'users': [
              {
                'id': 1,
                'name': 'Aarav Sharma',
                'phone': '9876543210',
                'email': 'aarav@swamiastro.in',
                'role': 'customer',
                'wallet_balance': 450,
                'is_suspended': false,
                'rbac_roles': [],
                'effective_permissions': [],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/consultations')) {
        return http.Response(
          jsonEncode({'success': true, 'consultations': [], 'bookings': [], 'orders': []}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/content')) {
        return http.Response(
          jsonEncode({'success': true, 'blogs': [], 'mall_items': []}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/support')) {
        return http.Response(
          jsonEncode({'success': true, 'questions': [], 'tickets': []}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/roles')) {
        if (req.method == 'POST') {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          customRoles.add({
            'id': 3,
            'slug': 'qa_moderator',
            'name': body['name'],
            'description': body['description'] ?? '',
            'is_system': false,
            'users_count': 0,
            'permissions': [
              {'id': 1, 'slug': 'admin.dashboard.view', 'name': 'View Admin Overview', 'group': 'analytics'},
            ],
          });
          return http.Response(
            jsonEncode({'success': true, 'role': customRoles.last}),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'roles': customRoles,
            'permissions': [
              {'id': 1, 'slug': 'admin.dashboard.view', 'name': 'View Admin Overview', 'group': 'analytics'},
              {'id': 2, 'slug': 'astrologers.kyc.review', 'name': 'Approve KYC', 'group': 'kyc'},
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(jsonEncode({'success': true}), 200);
    });

    final client = ApiClient(initialBaseUrl: 'https://test.local/api/v1', httpClient: adminClient);
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: _FakeRtcBridge()),
    );

    await tester.pumpWidget(
      SwamiAstroAcharyaApp(testState: state, initialStage: AcharyaAuthStage.login),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign In as Super Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In as Super Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Control Center'), findsOneWidget);
    expect(find.text('₹2400'), findsOneWidget);
    expect(find.text('KYC & Acharyas'), findsWidgets);
    expect(find.text('Payouts'), findsWidgets);
    expect(find.text('Roles & RBAC'), findsWidgets);

    // Open KYC & Acharyas -> Approve Acharya Devraj
    await tester.ensureVisible(find.text('KYC & Acharyas').first);
    await tester.tap(find.text('KYC & Acharyas').first);
    await tester.pumpAndSettle();
    expect(find.text('Acharya Devraj'), findsOneWidget);
    await tester.tap(find.text('Approve KYC'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Approve KYC').last);
    await tester.pumpAndSettle();
    expect(kycStatus, 'approved');

    // Open Payouts -> Settle Payout
    await tester.ensureVisible(find.text('Payouts').first);
    await tester.tap(find.text('Payouts').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settle Payout'));
    await tester.pumpAndSettle();
    expect(payoutStatus, 'Settled');

    // Open Roles & RBAC -> Create Custom Role
    await tester.ensureVisible(find.text('Roles & RBAC').first);
    await tester.tap(find.text('Roles & RBAC').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Role'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'QA Moderator');
    await tester.tap(find.text('Create Role'));
    await tester.pumpAndSettle();
    expect(find.text('QA Moderator'), findsOneWidget);
  });

  testWidgets('Restricted RBAC staff only sees permitted Admin modules', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final kycClient = MockClient((http.Request req) async {
      final p = req.url.path;
      if (p.endsWith('/astrologer/auth/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'token': 'kyc-tok',
            'user': {'id': 10, 'role': 'admin', 'name': 'Rohan KYC Reviewer', 'phone': '9000000002'},
            'astrologer': null,
            'roles': ['kyc_reviewer'],
            'permissions': ['admin.dashboard.view', 'astrologers.kyc.review'],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (p.endsWith('/admin/overview')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'overview': {'total_users': 5, 'pending_kyc': 1, 'total_astrologers': 21, 'online_astrologers': 10},
          }),
          200,
        );
      }
      if (p.endsWith('/admin/astrologers')) {
        return http.Response(jsonEncode({'success': true, 'astrologers': []}), 200);
      }
      return http.Response(jsonEncode({'success': true}), 200);
    });

    final client = ApiClient(initialBaseUrl: 'https://test.local/api/v1', httpClient: kycClient);
    final state = AstrologerState(
      apiClient: client,
      rtcService: AstrologerRtcService(api: client, bridge: _FakeRtcBridge()),
    );

    await tester.pumpWidget(
      SwamiAstroAcharyaApp(testState: state, initialStage: AcharyaAuthStage.login),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('KYC Reviewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('KYC Reviewer'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Control Center'), findsOneWidget);
    expect(find.text('KYC & Acharyas'), findsWidgets);
    expect(find.text('Payouts'), findsNothing);
    expect(find.text('Roles & RBAC'), findsNothing);
    expect(find.text('Users & Wallets'), findsNothing);
  });
}

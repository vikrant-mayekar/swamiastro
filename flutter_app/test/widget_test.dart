import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/data/seed_data.dart';
import 'package:swami_astro/main.dart';
import 'package:swami_astro/screens/auth_screens.dart';
import 'package:swami_astro/screens/consultation_call_screens.dart';
import 'package:swami_astro/screens/consultation_chat_screens.dart';
import 'package:swami_astro/screens/main_tabs.dart';
import 'package:swami_astro/services/api_client.dart';
import 'package:swami_astro/services/rtc_consultation_service.dart';
import 'package:swami_astro/state/app_state.dart';

class _FakeRtcDeviceBridge extends RtcDeviceBridge {
  bool denyMic;
  bool denyCamera;

  _FakeRtcDeviceBridge({this.denyMic = false, this.denyCamera = false});

  @override
  Future<MediaPermissionStatus> requestPermissions({required bool video}) async {
    if (denyMic) {
      return const MediaPermissionStatus(granted: false, microphone: false, camera: false);
    }
    if (video && denyCamera) {
      return const MediaPermissionStatus(granted: false, microphone: true, camera: false);
    }
    return MediaPermissionStatus(granted: true, microphone: true, camera: video);
  }

  @override
  Future<void> setSpeakerphone(bool enabled) async {}

  @override
  Future<void> setMicrophoneMuted(bool muted) async {}

  @override
  Future<bool> hasInternet() async => true;
}

class _FakeApiClient extends ApiClient {
  bool simulateOffline;
  final List<(String path, Map<String, dynamic> body)> postCalls = [];

  _FakeApiClient({this.simulateOffline = false}) : super(initialBaseUrl: 'http://localhost');

  @override
  Future<Map<String, dynamic>?> get(String path) async {
    if (simulateOffline) return null;
    if (path == '/rtc/config') {
      return {
        'success': true,
        'ice_servers': [
          {'urls': 'stun:stun.l.google.com:19302'},
        ],
      };
    }
    if (path.contains('/sync')) {
      return {
        'success': true,
        'wallet_balance': 420,
        'consultation': {
          'id': 91,
          'astrologer_id': 1,
          'astrologer_name': 'Ms. Maeve Lesch',
          'mode': 'call',
          'duration_mins': 1,
          'cost': 30,
          'rate_per_min': 30,
          'status': 'Active',
          'call_state': 'connected',
          'last_message': 'Connected',
          'messages': [],
        },
        'new_messages': [],
        'signals': [],
      };
    }
    return {'success': true};
  }

  @override
  Future<Map<String, dynamic>?> post(String path, Map<String, dynamic> body) async {
    postCalls.add((path, body));
    if (simulateOffline) return null;

    if (path == '/auth/send-otp') {
      return {'_statusCode': 200, 'success': true, 'message': 'OTP sent successfully', 'demo_otp': '1234'};
    }
    if (path == '/auth/verify-otp') {
      if (body['otp'] != '1234') {
        return {'_statusCode': 422, 'success': false, 'message': 'Invalid OTP entered. Use 1234 for demo verification.'};
      }
      return {
        '_statusCode': 200,
        'success': true,
        'token': 'test-token',
        'user': {
          'name': 'Aarav Sharma',
          'phone': body['phone'] ?? '9876543210',
          'email': 'aarav@swamiastro.in',
          'gender': 'Male',
          'dob': '14 Aug 1996',
          'tob': '07:45 AM',
          'pob': 'Jaipur, Rajasthan',
        },
      };
    }
    if (path == '/auth/login') {
      if (body['password'] != 'secret123') {
        return {'_statusCode': 401, 'success': false, 'message': 'Invalid mobile number or password.'};
      }
      return {
        '_statusCode': 200,
        'success': true,
        'token': 'test-token',
        'user': {'name': 'Aarav Sharma', 'phone': body['phone']},
      };
    }
    if (path == '/auth/register') {
      return {
        '_statusCode': 201,
        'success': true,
        'message': 'Account created successfully',
        'token': 'reg-token',
        'user': {
          'name': body['name'],
          'phone': body['phone'],
          'email': body['email'],
          'gender': body['gender'],
          'dob': body['dob'],
          'pob': body['pob'],
        },
      };
    }
    if (path == '/auth/forgot-password') {
      return {'_statusCode': 200, 'success': true, 'message': 'Email has been sent Successful'};
    }
    if (path == '/consultations/start') {
      final mode = body['mode'] ?? 'chat';
      return {
        '_statusCode': 201,
        'success': true,
        'consultation': {
          'id': 91,
          'astrologer_id': body['astrologer_id'] ?? 1,
          'astrologer_name': 'Ms. Maeve Lesch',
          'mode': mode,
          'duration_mins': 1,
          'cost': 0,
          'rate_per_min': mode == 'video' ? 40 : (mode == 'call' ? 30 : 20),
          'status': mode == 'chat' ? 'Active' : 'Ringing',
          'call_state': mode == 'chat' ? 'connected' : 'ringing',
          'last_message': 'Namaste! Ready for your consultation.',
          'structured_messages': [
            {
              'id': 1,
              'sender_role': 'astro',
              'message_type': 'text',
              'body': 'Namaste! Ready for your consultation.',
              'time': 'Now',
            }
          ],
        },
      };
    }
    if (path.endsWith('/message')) {
      return {
        '_statusCode': 200,
        'success': true,
        'message_item': {
          'id': 2,
          'sender_role': 'user',
          'message_type': body['message_type'] ?? 'text',
          'body': body['text'] ?? 'Test message',
          'time': 'Now',
        },
      };
    }
    if (path.endsWith('/tick')) {
      return {
        '_statusCode': 200,
        'success': true,
        'wallet_balance': 420,
        'cost': 30,
        'billed_mins': 1,
        'low_balance': false,
        'should_end': false,
      };
    }
    if (path.endsWith('/end')) {
      return {
        '_statusCode': 200,
        'success': true,
        'wallet_balance': 420,
        'cost': 30,
      };
    }
    return {'_statusCode': 200, 'success': true};
  }
}

void main() {
  testWidgets('Swami Astro premium onboarding slides navigate cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(apiClient: _FakeApiClient()),
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Swami Astro'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Daily Panchang.')), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Companion.')), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Verified Acharyas.')), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Select Your Language'), findsOneWidget);
  });

  testWidgets('Swami Astro premium auth screens validate and call backend cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeApi = _FakeApiClient();
    final state = AppState(apiClient: fakeApi);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Swami Astro'), findsOneWidget);
    expect(find.text('Log In To\nYour Account'), findsOneWidget);
    expect(find.text('Login with OTP'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Instant Demo Access (Aarav Sharma)'), findsOneWidget);

    // Navigate to Forgot Password screen and validate email
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'seeker@swamiastro.in');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Email has been sent Successful'), findsWidgets);
    expect(fakeApi.postCalls.any((c) => c.$1 == '/auth/forgot-password'), isTrue);

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();

    // Navigate to Register screen and verify validation + real backend registration
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Create Your Account'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);

    final regFields = find.byType(TextField);
    await tester.enterText(regFields.at(0), 'Meera Joshi');
    await tester.enterText(regFields.at(1), '9876501234');
    await tester.enterText(regFields.at(2), 'meera@swamiastro.in');
    await tester.enterText(regFields.at(3), 'secret123');
    await tester.ensureVisible(find.text('Female'));
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Thank you!'), findsOneWidget);
    expect(fakeApi.postCalls.any((c) => c.$1 == '/auth/register'), isTrue);
    expect(state.isAuthenticated, isTrue);
  });

  testWidgets('AppState never fakes authentication when backend is unreachable', (WidgetTester tester) async {
    final offlineApi = _FakeApiClient(simulateOffline: true);
    final state = AppState(apiClient: offlineApi);

    final otpErr = await state.sendOtp('9876543210');
    expect(otpErr.success, isFalse);

    final regErr = await state.registerUser(
      name: 'Test Seeker',
      phone: '9876543210',
      email: 'test@swamiastro.in',
      password: 'password123',
      gender: 'Male',
      dob: '14 Aug 1996',
      pob: 'Jaipur, Rajasthan',
    );
    expect(regErr, isNotNull);
    expect(state.isAuthenticated, isFalse);

    final loginErr = await state.loginWithPassword(phone: '9876543210', password: 'password123');
    expect(loginErr, isNotNull);
    expect(state.isAuthenticated, isFalse);
  });

  testWidgets('Swami Astro renders redesigned Home dashboard and 5-tab navigation shell', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(apiClient: _FakeApiClient()),
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Swami Astro'), findsOneWidget);
    expect(find.text('Search astrologers, Kundli, Tarot, Vastu...'), findsOneWidget);
    expect(find.text('Get Personal\nAstrology Guidance'), findsOneWidget);
    expect(find.text('Consult Now'), findsOneWidget);
    expect(find.text('Live Astrologers'), findsOneWidget);

    final mainScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Featured Astrologers'), 250, scrollable: mainScroll);
    expect(find.text('Featured Astrologers'), findsOneWidget);

    await tester.scrollUntilVisible(find.text("Today's Panchang"), 250, scrollable: mainScroll);
    expect(find.text('Daily Horoscope'), findsWidgets);
    expect(find.text("Today's Panchang"), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Astromall & Pooja Services'), 250, scrollable: mainScroll);
    expect(find.text('Latest from Blog'), findsOneWidget);
    expect(find.text('Astromall & Pooja Services'), findsOneWidget);

    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Astrologers')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Chat')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Reports')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Profile')), findsOneWidget);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Reports & Services'), findsOneWidget);
    expect(find.text('Kundli / Birth Chart'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Swami Astro Wallet'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Astrologers')));
    await tester.pumpAndSettle();
    expect(find.text('21 verified experts'), findsOneWidget);
    expect(find.text('Search name, Vedic, Tarot, Vastu...'), findsOneWidget);
    expect(find.text('All Modes'), findsOneWidget);
    expect(find.text('Call'), findsWidgets);
    expect(find.text('Chat'), findsWidgets);
    expect(find.text('Video'), findsWidgets);
    expect(find.text('Ms. Maeve Lesch'), findsOneWidget);

    // Real-time search filters live
    await tester.enterText(find.byType(TextField).first, 'Meera');
    await tester.pumpAndSettle();
    expect(find.text('1 verified experts'), findsOneWidget);
    expect(find.text('Acharya Meera Sharma'), findsOneWidget);
  });

  testWidgets('Redesigned Chat, Audio Call, Video Call and Permission Error Handling work cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeApi = _FakeApiClient();
    final state = AppState(
      apiClient: fakeApi,
      rtcService: RtcConsultationService(api: fakeApi, deviceBridge: _FakeRtcDeviceBridge()),
    );

    // 1. Chat Tab List View
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: MainShell(initialIndex: 2)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Consultations & Chat'), findsOneWidget);
    expect(find.text('Acharya Desk'), findsOneWidget);

    // 2. Individual Chat Consultation + Real Message Send
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: ConsultationChatScreen(astrologer: SeedData.astrologers.first)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Ms. Maeve Lesch'), findsOneWidget);
    expect(find.text('Write your question...'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'When is career promotion expected?');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('When is career promotion expected?'), findsOneWidget);
    expect(fakeApi.postCalls.any((c) => c.$1.endsWith('/message')), isTrue);

    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    expect(find.text('Chat Session Completed'), findsOneWidget);

    // 3. Audio Call Screen & End
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: ConsultationAudioCallScreen(astrologer: SeedData.astrologers.first)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mute'), findsOneWidget);
    expect(find.text('Earpiece'), findsOneWidget);
    expect(find.text('End'), findsOneWidget);
    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    expect(find.text('Audio Call Completed'), findsOneWidget);

    // 4. Video Call Screen with Camera Permission Denied handling
    final deniedState = AppState(
      apiClient: fakeApi,
      rtcService: RtcConsultationService(
        api: fakeApi,
        deviceBridge: _FakeRtcDeviceBridge(denyCamera: true),
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: deniedState,
        child: MaterialApp(home: ConsultationVideoCallScreen(astrologer: SeedData.astrologers.first)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Camera Permission Required'), findsWidgets);
    expect(find.text('Retry Connection'), findsOneWidget);
    expect(find.text('Continue via Chat'), findsOneWidget);

    // 5. Audio Call Screen with Microphone Permission Denied handling
    final micDeniedState = AppState(
      apiClient: fakeApi,
      rtcService: RtcConsultationService(
        api: fakeApi,
        deviceBridge: _FakeRtcDeviceBridge(denyMic: true),
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: micDeniedState,
        child: MaterialApp(home: ConsultationAudioCallScreen(astrologer: SeedData.astrologers.first)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Microphone Permission Required'), findsWidgets);
  });

  testWidgets('SwamiAstroApp root builds without errors', (WidgetTester tester) async {
    expect(ApiClient().baseUrl, 'https://swamiastroserver.swamiwebcraft.com/public/api/v1');
    await tester.pumpWidget(const SwamiAstroApp());
    expect(find.text('SWAMI ASTRO'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}

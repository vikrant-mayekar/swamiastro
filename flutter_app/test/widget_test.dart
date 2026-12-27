import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/main.dart';
import 'package:swami_astro/screens/auth_screens.dart';
import 'package:swami_astro/screens/main_tabs.dart';
import 'package:swami_astro/services/api_client.dart';
import 'package:swami_astro/state/app_state.dart';

class _FakeApiClient extends ApiClient {
  bool simulateOffline;
  final List<(String path, Map<String, dynamic> body)> postCalls = [];

  _FakeApiClient({this.simulateOffline = false}) : super(initialBaseUrl: 'http://localhost');

  @override
  Future<Map<String, dynamic>?> get(String path) async {
    if (simulateOffline) return null;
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

  testWidgets('SwamiAstroApp root builds without errors', (WidgetTester tester) async {
    expect(ApiClient().baseUrl, 'https://swamiastroserver.swamiwebcraft.com/public/api/v1');
    await tester.pumpWidget(const SwamiAstroApp());
    expect(find.text('SWAMI ASTRO'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}

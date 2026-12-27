import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/data/seed_data.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/screens/main_tabs.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';
import 'package:swami_astro/widgets/auth_components.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final auth = context.read<AppState>().isAuthenticated;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => auth ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Scaffold(
      body: InkWell(
        onTap: _goNext,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SwamiAstroLogo(size: 96),
                const SizedBox(height: 16),
                Text(
                  'SWAMI ASTRO',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: palette.deep,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Authentic Vedic Astrology • Kundli • Live Guidance',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 36),
                const StatusBadge(label: 'Trusted by 2M+ Seekers Across India'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSlideData {
  final String imageAsset;
  final String titlePrefix;
  final String titleHighlight;
  final String titleSuffix;
  final String description;

  const _OnboardingSlideData({
    required this.imageAsset,
    required this.titlePrefix,
    required this.titleHighlight,
    this.titleSuffix = '',
    required this.description,
  });
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _entryController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  int _index = 0;
  bool _ctaPressed = false;

  static const _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      imageAsset: 'assets/images/onboarding/onboarding_1.png',
      titlePrefix: 'Explore the Cosmos &\n',
      titleHighlight: 'Daily Panchang.',
      description:
          'Free North Indian Kundli charts, 36-point Gun Milan, and auspicious daily Muhurat timing.',
    ),
    _OnboardingSlideData(
      imageAsset: 'assets/images/onboarding/onboarding_2.png',
      titlePrefix: 'Your Personal\n',
      titleHighlight: 'Swami Astro',
      titleSuffix: '\nCompanion.',
      description:
          'Connecting you with expert Vedic astrologers for personalized cosmic insights and spiritual guidance.',
    ),
    _OnboardingSlideData(
      imageAsset: 'assets/images/onboarding/onboarding_3.png',
      titlePrefix: 'Talk, Chat or Video Call\n',
      titleHighlight: 'Verified Acharyas.',
      description:
          'Private 1-on-1 consultations at transparent per-minute rates with instant wallet billing.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _cardFade = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LanguageScreen(isOnboarding: true)),
    );
  }

  void _handleNext() {
    if (_index < _slides.length - 1) {
      _pageController.animateToPage(
        _index + 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.onboardingLightOrange,
              AppColors.background,
            ],
            stops: [0.0, 0.45, 0.92],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxH = constraints.maxHeight;
              final isCompact = maxH < 670;
              final headerPadTop = isCompact ? 10.0 : 16.0;
              final cardMinHeight = (maxH * 0.44).clamp(270.0, 355.0);

              return Column(
                children: [
                  // Top Brand Header
                  Padding(
                    padding: EdgeInsets.only(top: headerPadTop, bottom: 4),
                    child: Column(
                      children: [
                        SwamiAstroLogo(size: isCompact ? 42 : 50),
                        const SizedBox(height: 6),
                        Text(
                          'Swami Astro',
                          style: TextStyle(
                            fontSize: isCompact ? 20 : 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                            color: AppColors.onboardingText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 72,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.onboardingOrange,
                                AppColors.onboardingGold,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Illustration + Overlapping Content Area
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (value) => setState(() => _index = value),
                      itemBuilder: (context, i) {
                        final slide = _slides[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            children: [
                              // Visual Illustration Stage
                              Expanded(
                                child: Center(
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 320),
                                    opacity: _index == i ? 1.0 : 0.65,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Image.asset(
                                        slide.imageAsset,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Premium Onboarding Content Card
                              FadeTransition(
                                opacity: _cardFade,
                                child: SlideTransition(
                                  position: _cardSlide,
                                  child: Container(
                                    width: double.infinity,
                                    constraints: BoxConstraints(minHeight: cardMinHeight),
                                    margin: EdgeInsets.only(bottom: isCompact ? 12 : 18),
                                    padding: EdgeInsets.fromLTRB(
                                      22,
                                      isCompact ? 22 : 28,
                                      22,
                                      isCompact ? 18 : 22,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(
                                        color: AppColors.onboardingLightOrange,
                                        width: 1.4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.onboardingOrange.withValues(alpha: 0.09),
                                          blurRadius: 28,
                                          spreadRadius: 1,
                                          offset: const Offset(0, 12),
                                        ),
                                        BoxShadow(
                                          color: const Color(0xFF351B12).withValues(alpha: 0.06),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          children: [
                                            RichText(
                                              textAlign: TextAlign.center,
                                              text: TextSpan(
                                                style: TextStyle(
                                                  fontSize: isCompact ? 21 : 24,
                                                  height: 1.24,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.onboardingText,
                                                  letterSpacing: -0.3,
                                                ),
                                                children: [
                                                  TextSpan(text: slide.titlePrefix),
                                                  TextSpan(
                                                    text: slide.titleHighlight,
                                                    style: const TextStyle(
                                                      color: AppColors.onboardingOrange,
                                                    ),
                                                  ),
                                                  if (slide.titleSuffix.isNotEmpty)
                                                    TextSpan(text: slide.titleSuffix),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: isCompact ? 10 : 14),
                                            ConstrainedBox(
                                              constraints: const BoxConstraints(maxWidth: 310),
                                              child: Text(
                                                slide.description,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: isCompact ? 13.5 : 14.5,
                                                  height: 1.48,
                                                  fontWeight: FontWeight.w400,
                                                  color: AppColors.onboardingSecondaryText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        Column(
                                          children: [
                                            SizedBox(height: isCompact ? 14 : 20),
                                            // Pagination Indicators
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: List.generate(_slides.length, (dotIdx) {
                                                final active = dotIdx == _index;
                                                return GestureDetector(
                                                  onTap: () => _pageController.animateToPage(
                                                    dotIdx,
                                                    duration: const Duration(milliseconds: 350),
                                                    curve: Curves.easeOutCubic,
                                                  ),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(milliseconds: 260),
                                                    curve: Curves.easeOutCubic,
                                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                                    width: active ? 24 : 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: active
                                                          ? AppColors.onboardingOrange
                                                          : const Color(0xFFF3D8C0),
                                                      borderRadius: BorderRadius.circular(999),
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ),
                                            SizedBox(height: isCompact ? 16 : 22),

                                            // Bottom Navigation Area: Skip + Gradient Pill CTA
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                TextButton(
                                                  onPressed: _finish,
                                                  style: TextButton.styleFrom(
                                                    foregroundColor: AppColors.onboardingSecondaryText,
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Skip',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.onboardingSecondaryText,
                                                    ),
                                                  ),
                                                ),
                                                GestureDetector(
                                                  onTapDown: (_) => setState(() => _ctaPressed = true),
                                                  onTapUp: (_) {
                                                    setState(() => _ctaPressed = false);
                                                    _handleNext();
                                                  },
                                                  onTapCancel: () => setState(() => _ctaPressed = false),
                                                  child: AnimatedScale(
                                                    scale: _ctaPressed ? 0.96 : 1.0,
                                                    duration: const Duration(milliseconds: 120),
                                                    child: Container(
                                                      height: 48,
                                                      constraints: const BoxConstraints(minWidth: 136),
                                                      padding: const EdgeInsets.symmetric(horizontal: 24),
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(999),
                                                        gradient: const LinearGradient(
                                                          begin: Alignment.topLeft,
                                                          end: Alignment.bottomRight,
                                                          colors: [
                                                            AppColors.onboardingOrange,
                                                            AppColors.onboardingDeepOrange,
                                                          ],
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: AppColors.onboardingOrange.withValues(alpha: 0.34),
                                                            blurRadius: 14,
                                                            offset: const Offset(0, 6),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Text(
                                                            isLast ? 'Start' : 'Next',
                                                            style: const TextStyle(
                                                              fontSize: 15.5,
                                                              fontWeight: FontWeight.w700,
                                                              color: Colors.white,
                                                            ),
                                                          ),
                                                          const SizedBox(width: 6),
                                                          const Icon(
                                                            Icons.arrow_forward_rounded,
                                                            size: 18,
                                                            color: Colors.white,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  final bool isOnboarding;
  const LanguageScreen({super.key, this.isOnboarding = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: isOnboarding ? null : AppBar(title: const Text('Language Settings')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Your Language',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Horoscopes, Panchang greetings, and astrologer suggestions adapt to your selection.',
                style: TextStyle(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: SeedData.languages.length,
                  itemBuilder: (ctx, i) {
                    final item = SeedData.languages[i];
                    final selected = state.user.language == item['code'];
                    return AppCard(
                      color: selected ? state.palette.light : AppColors.white,
                      borderColor: selected ? state.palette.primary : AppColors.border,
                      onTap: () => state.setLanguage(item['code']!),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item['native']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                              Icon(
                                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: selected ? state.palette.primary : AppColors.mutedText,
                                size: 20,
                              ),
                            ],
                          ),
                          Text(item['name']!, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                          Text(
                            '“${item['greeting']}”',
                            style: TextStyle(color: state.palette.deep, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (isOnboarding) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Text(isOnboarding ? 'Confirm & Continue' : 'Save Language'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final RegExp _authEmailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController(text: '9876543210');
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _demoLoading = false;
  String? _error;
  String? _phoneError;
  String? _passError;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  String? _cleanTenDigitPhone() {
    final clean = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    return clean.length == 10 ? clean : null;
  }

  Future<void> _continueWithOtp() async {
    final clean = _cleanTenDigitPhone();
    if (clean == null) {
      setState(() {
        _phoneError = 'Please enter a valid 10-digit mobile number.';
        _error = null;
      });
      return;
    }
    setState(() {
      _phoneError = null;
      _passError = null;
      _error = null;
      _loading = true;
    });
    final res = await context.read<AppState>().sendOtp(clean);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!res.success) {
      setState(() => _error = res.message);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OtpScreen()));
  }

  Future<void> _loginWithPassword() async {
    final clean = _cleanTenDigitPhone();
    final pass = _passCtrl.text;
    setState(() {
      _phoneError = clean == null ? 'Please enter a valid 10-digit mobile number.' : null;
      _passError = pass.trim().isEmpty ? 'Enter your password or continue with OTP.' : null;
      _error = null;
    });
    if (clean == null || pass.trim().isEmpty) return;

    setState(() => _loading = true);
    final err = await context.read<AppState>().loginWithPassword(
          phone: clean,
          password: pass,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  Future<void> _instantDemo() async {
    setState(() {
      _error = null;
      _demoLoading = true;
    });
    final err = await context.read<AppState>().loginInstantDemo();
    if (!mounted) return;
    setState(() => _demoLoading = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hasPassword = _passCtrl.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 82),
          ),
          SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                          decoration: const BoxDecoration(
                            gradient: AuthTokens.loginHeaderGradient,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(AuthTokens.headerBottomRadius),
                            ),
                          ),
                          child: AuthenticationHeader(
                            orangeHeader: true,
                            showAstrologerBadge: true,
                            title: 'Log In To\nYour Account',
                            subtitle: 'Access your account for personalized astrology guidance.',
                            languageLabel: state.currentLangInfo['native']!,
                            onLanguageTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const LanguageScreen()),
                            ),
                            onBack: () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                                );
                              }
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                          child: Column(
                            children: [
                              if (_error != null) ErrorBanner(message: _error!),
                              PhoneNumberInput(
                                controller: _phoneCtrl,
                                label: 'Enter your Mobile No',
                                errorText: _phoneError,
                                onChanged: (_) {
                                  if (_phoneError != null || _error != null) {
                                    setState(() {
                                      _phoneError = null;
                                      _error = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 14),
                              PasswordInput(
                                controller: _passCtrl,
                                label: 'Password (or continue with OTP)',
                                errorText: _passError,
                                onChanged: (_) => setState(() {
                                  _passError = null;
                                  _error = null;
                                }),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    "Don't have an account? ",
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.authSecondaryText,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                    ),
                                    child: const Text(
                                      'Register',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: AppColors.authPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              PrimaryButton(
                                label: hasPassword ? 'Log In' : 'Login with OTP',
                                isLoading: _loading,
                                onPressed: hasPassword ? _loginWithPassword : _continueWithOtp,
                              ),
                              if (hasPassword) ...[
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: _loading ? null : _continueWithOtp,
                                  child: const Text(
                                    'Continue with OTP instead',
                                    style: TextStyle(
                                      color: AppColors.authPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                                ),
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.authPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              if (!kReleaseMode || const bool.fromEnvironment('ENABLE_DEMO_MODE')) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Expanded(child: Divider(color: AppColors.authBorder)),
                                    Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 12),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.authWhite,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.authBorder),
                                      ),
                                      child: const Text(
                                        'OR',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.authSecondaryText,
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider(color: AppColors.authBorder)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                SocialOrOtpButton(
                                  label: 'Instant Demo Access (Aarav Sharma)',
                                  icon: Icons.person_outline_rounded,
                                  isLoading: _demoLoading,
                                  onPressed: _instantDemo,
                                ),
                              ],
                              const SizedBox(height: 44),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  String? _emailError;
  String? _successMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (!_authEmailRegex.hasMatch(email)) {
      setState(() {
        _emailError = 'Please enter a valid email address.';
        _error = null;
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _emailError = null;
      _error = null;
      _successMessage = null;
      _loading = true;
    });

    final res = await context.read<AppState>().forgotPassword(email);
    if (!mounted) return;
    setState(() => _loading = false);

    if (!res.success) {
      setState(() => _error = res.message);
      return;
    }

    setState(() => _successMessage = res.message);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.authBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.authLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_outlined,
                size: 32,
                color: AppColors.authPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              res.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.authText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Check $email for your password reset instructions.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.authSecondaryText,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Back to Login',
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 82),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AuthenticationHeader(
                          title: 'Forgot Password?',
                          subtitle:
                              "No worries! Enter your email address and we'll send you a link to reset your password.",
                          onBack: () => Navigator.of(context).pop(),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Image.asset(
                                  'assets/images/auth/03-kundli-book-diya.png',
                                  height: 162,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (_error != null) ErrorBanner(message: _error!),
                              if (_successMessage != null)
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.successSoft,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.success.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline, color: AppColors.success, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _successMessage!,
                                          style: const TextStyle(
                                            color: AppColors.success,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              CustomTextInput(
                                controller: _emailCtrl,
                                label: 'Enter your email address',
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.done,
                                errorText: _emailError,
                                onChanged: (_) {
                                  if (_emailError != null || _error != null) {
                                    setState(() {
                                      _emailError = null;
                                      _error = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    "We'll send you instructions to reset your password.",
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.authSecondaryText,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              PrimaryButton(
                                label: 'Submit',
                                isLoading: _loading,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpCtrl = TextEditingController(text: '1234');
  String? _error;
  bool _verifying = false;
  bool _resending = false;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 4) {
      setState(() => _error = 'Please enter the 4-digit OTP.');
      return;
    }
    setState(() {
      _verifying = true;
      _error = null;
    });
    final err = await context.read<AppState>().verifyOtp(otp);
    if (!mounted) return;
    setState(() => _verifying = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  Future<void> _resendOtp() async {
    final phone = context.read<AppState>().pendingPhone;
    setState(() {
      _resending = true;
      _error = null;
    });
    final res = await context.read<AppState>().sendOtp(phone);
    if (!mounted) return;
    setState(() => _resending = false);
    if (!res.success) {
      setState(() => _error = res.message);
      return;
    }
    showAppToast(context, 'OTP resent to +91 $phone');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 76),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 48),
              child: Column(
                children: [
                  AuthenticationHeader(
                    title: 'OTP Verification',
                    subtitle: 'A 4 digit code has been sent to +91 ${state.pendingPhone} (demo: 1234)',
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.authWhite,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.authBorder),
                        boxShadow: AuthTokens.cardShadow,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: AppColors.authLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.phonelink_lock_rounded,
                              size: 32,
                              color: AppColors.authPrimary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (_error != null) ErrorBanner(message: _error!),
                          TextField(
                            controller: _otpCtrl,
                            maxLength: 4,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 14,
                              color: AppColors.authText,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: AppColors.authBackground,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: AppColors.authBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: AppColors.authBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: AppColors.authPrimary, width: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Verify OTP',
                            isLoading: _verifying,
                            onPressed: _verify,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _resending ? null : _resendOtp,
                            child: Text(
                              _resending ? 'Sending...' : "Didn't receive OTP Code? Resend",
                              style: const TextStyle(
                                color: AppColors.authPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '14 Aug 1996');
  final _pobCtrl = TextEditingController(text: 'Jaipur, Rajasthan');

  String _gender = 'Male';
  bool _agreed = true;
  bool _loading = false;
  bool _created = false;

  String? _error;
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _dobCtrl.dispose();
    _pobCtrl.dispose();
    super.dispose();
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.authBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Terms of Service',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.authText),
        ),
        content: const Text(
          'By creating a Swami Astro account, you agree to respectful guidance during consultations, transparent per-minute wallet billing, and private use of generated Kundli and Panchang reports.',
          style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.authSecondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: AppColors.authPrimary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _signUp() async {
    final name = _nameCtrl.text.trim();
    final cleanPhone = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;

    String? nameErr;
    String? phoneErr;
    String? emailErr;
    String? passErr;
    String? formErr;

    if (name.length < 2) {
      nameErr = 'Please enter your full name.';
    }
    if (cleanPhone.length != 10) {
      phoneErr = 'Enter a valid 10-digit mobile number.';
    }
    if (!_authEmailRegex.hasMatch(email)) {
      emailErr = 'Enter a valid email address.';
    }
    if (password.length < 6) {
      passErr = 'Password must be at least 6 characters.';
    }
    if (!_agreed) {
      formErr = 'Please accept the Terms of Service and Privacy Policy.';
    }

    setState(() {
      _nameError = nameErr;
      _phoneError = phoneErr;
      _emailError = emailErr;
      _passError = passErr;
      _error = formErr;
    });

    if (nameErr != null || phoneErr != null || emailErr != null || passErr != null || formErr != null) {
      return;
    }

    setState(() => _loading = true);
    final apiError = await context.read<AppState>().registerUser(
          name: name,
          phone: cleanPhone,
          email: email,
          password: password,
          gender: _gender,
          dob: _dobCtrl.text.trim(),
          pob: _pobCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _loading = false);

    if (apiError != null) {
      setState(() => _error = apiError);
      return;
    }
    setState(() => _created = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_created) {
      return Scaffold(
        backgroundColor: AppColors.authBackground,
        body: Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AuthTempleFooter(height: 82),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/auth/01-swami-astro-brand-logo.png',
                        width: 78,
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: AppColors.successSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 40,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Thank you!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.authText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Your Swami Astro account has been created.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.authSecondaryText,
                        ),
                      ),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        label: 'Get Started',
                        onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const MainShell()),
                          (_) => false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 72),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: 44),
              child: Column(
                children: [
                  AuthenticationHeader(
                    title: 'Create Your Account',
                    subtitle: 'Join Swami Astro and get personalized astrology guidance.',
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Column(
                      children: [
                        if (_error != null) ErrorBanner(message: _error!),
                        CustomTextInput(
                          controller: _nameCtrl,
                          label: 'Enter your Name',
                          prefixIcon: Icons.person_outline_rounded,
                          errorText: _nameError,
                          onChanged: (_) {
                            if (_nameError != null) setState(() => _nameError = null);
                          },
                        ),
                        const SizedBox(height: 12),
                        PhoneNumberInput(
                          controller: _phoneCtrl,
                          label: 'Mobile Number',
                          errorText: _phoneError,
                          onChanged: (_) {
                            if (_phoneError != null) setState(() => _phoneError = null);
                          },
                        ),
                        const SizedBox(height: 12),
                        CustomTextInput(
                          controller: _emailCtrl,
                          label: 'Enter your Email',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          errorText: _emailError,
                          onChanged: (_) {
                            if (_emailError != null) setState(() => _emailError = null);
                          },
                        ),
                        const SizedBox(height: 12),
                        PasswordInput(
                          controller: _passCtrl,
                          label: 'Create Password',
                          errorText: _passError,
                          onChanged: (_) {
                            if (_passError != null) setState(() => _passError = null);
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DatePickerField(
                                controller: _dobCtrl,
                                label: 'Birth Date',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CitySearchField(
                                controller: _pobCtrl,
                                label: 'Birth City',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        GenderSelector(
                          value: _gender,
                          onChanged: (g) => setState(() => _gender = g),
                        ),
                        const SizedBox(height: 14),
                        CustomCheckbox(
                          value: _agreed,
                          onChanged: (val) => setState(() {
                            _agreed = val;
                            if (val && _error == 'Please accept the Terms of Service and Privacy Policy.') {
                              _error = null;
                            }
                          }),
                          onTermsTap: _showTermsDialog,
                          onPrivacyTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Sign Up',
                          isLoading: _loading,
                          onPressed: _signUp,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.authSecondaryText,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: const Text(
                                'Log In',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.authPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

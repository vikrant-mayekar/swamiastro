import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

class AstrologerSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const AstrologerSplashScreen({super.key, required this.onFinished});

  @override
  State<AstrologerSplashScreen> createState() => _AstrologerSplashScreenState();
}

class _AstrologerSplashScreenState extends State<AstrologerSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _navTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            stops: [0.0, 0.48, 0.95],
          ),
        ),
        child: SafeArea(
          child: InkWell(
            onTap: widget.onFinished,
            child: FadeTransition(
              opacity: _fade,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 108,
                        height: 108,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: AppColors.onboardingGold, width: 2.2),
                          boxShadow: AppTheme.cardAmbientShadow,
                        ),
                        child: Image.asset(
                          'assets/images/auth/01-swami-astro-brand-logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Image.asset(
                            'assets/images/swami_astro_logo.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'SWAMI ASTRO',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: AppColors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'ACHARYA PARTNER APP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.onboardingText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Verified Consultations • Kundli Insights • Earnings',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.lightOrange,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.softPeach),
                        ),
                        child: const Text(
                          'Verified Vedic Astrology Partner Portal',
                          style: TextStyle(
                            color: AppColors.deepOrange,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AstrologerOnboardingScreen extends StatefulWidget {
  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;

  const AstrologerOnboardingScreen({
    super.key,
    required this.onLoginTap,
    required this.onRegisterTap,
  });

  @override
  State<AstrologerOnboardingScreen> createState() => _AstrologerOnboardingScreenState();
}

class _OnboardingSlideData {
  final String badge;
  final String titlePrefix;
  final String titleHighlight;
  final String description;
  final String assetPath;

  const _OnboardingSlideData({
    required this.badge,
    required this.titlePrefix,
    required this.titleHighlight,
    required this.description,
    required this.assetPath,
  });
}

class _AstrologerOnboardingScreenState extends State<AstrologerOnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _entryController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  int _pageIndex = 0;

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      badge: 'VERIFIED ACHARYA NETWORK',
      titlePrefix: 'Guide Seekers Across the\n',
      titleHighlight: 'Swami Astro Ecosystem.',
      description:
          'Deliver private 1-on-1 Vedic astrology, Tarot, Vastu, and Kundli consultations via Live Chat, Audio Call, and HD Video.',
      assetPath: 'assets/images/onboarding/onboarding_1.png',
    ),
    _OnboardingSlideData(
      badge: 'REAL-TIME AVAILABILITY',
      titlePrefix: 'Manage Requests & Set Your\n',
      titleHighlight: 'Own Consultation Schedule.',
      description:
          'Go Online, Busy, or Offline anytime. Instant customer requests appear live with birth charts and transparent per-minute billing.',
      assetPath: 'assets/images/onboarding/onboarding_2.png',
    ),
    _OnboardingSlideData(
      badge: 'FAST BANK SETTLEMENTS',
      titlePrefix: 'Track Commission Splits &\n',
      titleHighlight: 'Withdraw Earnings Seamlessly.',
      description:
          'View daily, weekly, and monthly analytics, per-session revenue logs, and direct bank payouts from your Acharya Partner desk.',
      assetPath: 'assets/images/onboarding/onboarding_3.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _cardFade = CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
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
              final cardMinHeight = (maxH * 0.42).clamp(260.0, 345.0);

              return Column(
                children: [
                  // Centered Brand Header matching User App
                  Padding(
                    padding: EdgeInsets.fromLTRB(18, isCompact ? 8 : 14, 18, 4),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          children: [
                            Image.asset(
                              'assets/images/auth/01-swami-astro-brand-logo.png',
                              width: isCompact ? 42 : 48,
                              height: isCompact ? 40 : 46,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Image.asset(
                                'assets/images/swami_astro_logo.jpg',
                                width: 44,
                                height: 44,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Swami Astro',
                              style: TextStyle(
                                fontSize: isCompact ? 19 : 22,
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
                        Positioned(
                          right: 0,
                          top: 0,
                          child: TextButton(
                            onPressed: widget.onLoginTap,
                            child: const Text(
                              'Partner Login',
                              style: TextStyle(
                                color: AppColors.primaryOrange,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Illustration + Overlapping Luxury Card
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) => setState(() => _pageIndex = index),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 300),
                                    opacity: _pageIndex == index ? 1.0 : 0.65,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Image.asset(
                                        slide.assetPath,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              FadeTransition(
                                opacity: _cardFade,
                                child: SlideTransition(
                                  position: _cardSlide,
                                  child: Container(
                                    width: double.infinity,
                                    constraints: BoxConstraints(minHeight: cardMinHeight),
                                    margin: EdgeInsets.only(bottom: isCompact ? 10 : 16),
                                    padding: EdgeInsets.fromLTRB(
                                      22,
                                      isCompact ? 18 : 24,
                                      22,
                                      isCompact ? 16 : 20,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(
                                        color: AppColors.onboardingLightOrange,
                                        width: 1.4,
                                      ),
                                      boxShadow: AppTheme.cardAmbientShadow,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.lightOrange,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                slide.badge,
                                                style: const TextStyle(
                                                  color: AppColors.deepOrange,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.7,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: isCompact ? 10 : 12),
                                            RichText(
                                              textAlign: TextAlign.center,
                                              text: TextSpan(
                                                style: TextStyle(
                                                  fontSize: isCompact ? 20 : 22.5,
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
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: isCompact ? 8 : 12),
                                            Text(
                                              slide.description,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: isCompact ? 13 : 14,
                                                height: 1.45,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            SizedBox(height: isCompact ? 12 : 16),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: List.generate(_slides.length, (i) {
                                                final active = i == _pageIndex;
                                                return AnimatedContainer(
                                                  duration: const Duration(milliseconds: 240),
                                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                                  width: active ? 24 : 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: active
                                                        ? AppColors.onboardingOrange
                                                        : const Color(0xFFF3D8C0),
                                                    borderRadius: BorderRadius.circular(999),
                                                  ),
                                                );
                                              }),
                                            ),
                                            SizedBox(height: isCompact ? 14 : 18),
                                            Row(
                                              children: [
                                                TextButton(
                                                  onPressed: widget.onLoginTap,
                                                  child: const Text(
                                                    'Skip',
                                                    style: TextStyle(
                                                      color: AppColors.textSecondary,
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ),
                                                const Spacer(),
                                                SizedBox(
                                                  width: isLast ? 176 : 120,
                                                  child: PrimaryGradientButton(
                                                    height: 46,
                                                    pill: true,
                                                    label: isLast ? 'Start Registration' : 'Next',
                                                    icon: isLast
                                                        ? Icons.arrow_forward_rounded
                                                        : null,
                                                    onPressed: () {
                                                      if (!isLast) {
                                                        _pageController.nextPage(
                                                          duration: const Duration(
                                                            milliseconds: 300,
                                                          ),
                                                          curve: Curves.easeOutCubic,
                                                        );
                                                      } else {
                                                        widget.onRegisterTap();
                                                      }
                                                    },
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

class AstrologerLoginScreen extends StatefulWidget {
  final VoidCallback onOpenRegister;
  final VoidCallback onBackToOnboarding;

  const AstrologerLoginScreen({
    super.key,
    required this.onOpenRegister,
    required this.onBackToOnboarding,
  });

  @override
  State<AstrologerLoginScreen> createState() => _AstrologerLoginScreenState();
}

class _AstrologerLoginScreenState extends State<AstrologerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = context.read<AstrologerState>();
    await state.loginWithPassword(_phoneCtrl.text, _passwordCtrl.text);
  }

  Future<void> _loginWithOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit mobile number first.')),
      );
      return;
    }
    final state = context.read<AstrologerState>();
    final sent = await state.sendOtp(phone);
    if (!mounted) return;
    if (sent) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AstrologerOtpScreen(
            phone: phone,
            onNeedsRegistration: widget.onOpenRegister,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    return Scaffold(
      backgroundColor: AppColors.background,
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
                        AuthenticationHeader(
                          orangeHeader: true,
                          showAstrologerBadge: true,
                          title: 'Acharya Partner\nLog In',
                          subtitle:
                              'Accept live audio, video & chat consultations and manage your earnings.',
                          onBack: widget.onBackToOnboarding,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: state.selectedLanguage,
                                dropdownColor: AppColors.deepOrange,
                                isDense: true,
                                iconEnabledColor: Colors.white,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                items: const ['English', 'Hindi', 'Sanskrit', 'Marathi']
                                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) state.setLanguage(val);
                                },
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (state.lastError != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorSoft,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.error.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            state.lastError!,
                                            style: const TextStyle(
                                              color: AppColors.error,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: AppTheme.softShadow,
                                  ),
                                  child: TextFormField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration: const InputDecoration(
                                      labelText: 'Mobile Number (+91)',
                                      hintText: '9876540001',
                                      prefixIcon: Icon(
                                        Icons.phone_android_rounded,
                                        color: AppColors.primaryOrange,
                                      ),
                                    ),
                                    validator: (v) {
                                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                                      if (digits.length < 10) {
                                        return 'Enter a valid 10-digit Acharya mobile number';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: AppTheme.softShadow,
                                  ),
                                  child: TextFormField(
                                    controller: _passwordCtrl,
                                    obscureText: _obscurePassword,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      hintText: 'Enter your Acharya password',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppColors.primaryOrange,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _obscurePassword = !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if ((v ?? '').length < 6) {
                                        return 'Password must be at least 6 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 20),
                                PrimaryGradientButton(
                                  pill: true,
                                  label: 'Log In to Acharya Desk',
                                  loading: state.loading,
                                  icon: Icons.login_rounded,
                                  onPressed: _submitPasswordLogin,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: state.loading ? null : _loginWithOtp,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryOrange,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: AppColors.primaryOrange),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: const Icon(Icons.sms_outlined),
                                  label: const Text(
                                    'Continue with OTP',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (!kReleaseMode || const bool.fromEnvironment('ENABLE_DEMO_MODE')) ...[
                                  const SizedBox(height: 18),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.94),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: AppColors.border),
                                      boxShadow: AppTheme.softShadow,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Seeded Partner & Admin Accounts (Testing)',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Acharya Meera (+91 9876540001) • Super Admin (+91 9000000001) • KYC Desk (+91 9000000002) • Pass: password123',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            TextButton(
                                              onPressed: state.loading
                                                  ? null
                                                  : () {
                                                      _phoneCtrl.text = '9876540001';
                                                      _passwordCtrl.text = 'password123';
                                                      _submitPasswordLogin();
                                                    },
                                              child: const Text(
                                                'Sign In as Acharya Meera Sharma →',
                                                style: TextStyle(
                                                  color: AppColors.primaryOrange,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            OutlinedButton(
                                              onPressed: state.loading
                                                  ? null
                                                  : () {
                                                      _phoneCtrl.text = '9000000001';
                                                      _passwordCtrl.text = 'password123';
                                                      _submitPasswordLogin();
                                                    },
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: AppColors.deepOrange,
                                                side: const BorderSide(color: AppColors.primaryOrange),
                                              ),
                                              child: const Text(
                                                'Sign In as Super Admin',
                                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                              ),
                                            ),
                                            OutlinedButton(
                                              onPressed: state.loading
                                                  ? null
                                                  : () {
                                                      _phoneCtrl.text = '9000000002';
                                                      _passwordCtrl.text = 'password123';
                                                      _submitPasswordLogin();
                                                    },
                                              child: const Text(
                                                'KYC Reviewer',
                                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      'New to Swami Astro? ',
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                    GestureDetector(
                                      onTap: widget.onOpenRegister,
                                      child: const Text(
                                        'Apply & Register',
                                        style: TextStyle(
                                          color: AppColors.primaryOrange,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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

class AstrologerOtpScreen extends StatefulWidget {
  final String phone;
  final VoidCallback onNeedsRegistration;

  const AstrologerOtpScreen({
    super.key,
    required this.phone,
    required this.onNeedsRegistration,
  });

  @override
  State<AstrologerOtpScreen> createState() => _AstrologerOtpScreenState();
}

class _AstrologerOtpScreenState extends State<AstrologerOtpScreen> {
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otpCtrl.text.trim().length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 4-digit OTP code (demo: 1234).')),
      );
      return;
    }
    final state = context.read<AstrologerState>();
    final res = await state.verifyOtp(widget.phone, _otpCtrl.text);
    if (!mounted) return;
    if (res['success'] == true) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (res['requires_registration'] == true) {
      Navigator.of(context).pop();
      widget.onNeedsRegistration();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 80),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthenticationHeader(
                    title: 'Verify Acharya OTP',
                    subtitle:
                        'We sent a 4-digit OTP to +91 ${widget.phone}. Use 1234 for demo verification.',
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/images/auth/03-kundli-book-diya.png',
                            height: 118,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _otpCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          decoration: const InputDecoration(
                            labelText: '4-Digit OTP',
                            hintText: '1234',
                            prefixIcon: Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ),
                        if (state.lastError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            state.lastError!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        PrimaryGradientButton(
                          pill: true,
                          label: 'Verify & Continue',
                          loading: state.loading,
                          onPressed: _verify,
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

class AstrologerRegisterScreen extends StatefulWidget {
  final VoidCallback onOpenLogin;

  const AstrologerRegisterScreen({super.key, required this.onOpenLogin});

  @override
  State<AstrologerRegisterScreen> createState() => _AstrologerRegisterScreenState();
}

class _AstrologerRegisterScreenState extends State<AstrologerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '14 Aug 1988');
  final _cityCtrl = TextEditingController(text: 'Varanasi, Uttar Pradesh');
  final _expCtrl = TextEditingController(text: '8');
  final _bioCtrl = TextEditingController();
  final _chatRateCtrl = TextEditingController(text: '30');
  final _callRateCtrl = TextEditingController(text: '45');
  final _videoRateCtrl = TextEditingController(text: '60');
  final _govIdCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _bankAccCtrl = TextEditingController();
  final _bankIfscCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  String _gender = 'Male';
  bool _obscurePassword = true;
  bool _photoAttached = false;
  bool _govDocAttached = false;
  bool _certDocAttached = false;
  bool _otpSent = false;

  final List<String> _selectedLanguages = ['Hindi', 'English'];
  final List<String> _selectedSpecs = ['Vedic Astrology', 'Kundli Matching'];

  static const _allLanguages = [
    'Hindi',
    'English',
    'Sanskrit',
    'Marathi',
    'Gujarati',
    'Tamil',
    'Bengali',
  ];

  static const _allSpecs = [
    'Vedic Astrology',
    'Kundli Matching',
    'KP Astrology',
    'Tarot Reading',
    'Numerology',
    'Vastu',
    'Palmistry',
    'Lal Kitab',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _dobCtrl.dispose();
    _cityCtrl.dispose();
    _expCtrl.dispose();
    _bioCtrl.dispose();
    _chatRateCtrl.dispose();
    _callRateCtrl.dispose();
    _videoRateCtrl.dispose();
    _govIdCtrl.dispose();
    _panCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccCtrl.dispose();
    _bankIfscCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1988, 8, 14),
      firstDate: DateTime(1945),
      lastDate: DateTime(2005),
    );
    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  Future<void> _sendVerificationOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit mobile number first.')),
      );
      return;
    }
    final state = context.read<AstrologerState>();
    final ok = await state.sendOtp(phone);
    if (!mounted) return;
    if (ok) {
      setState(() => _otpSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent to your mobile (demo: 1234).')),
      );
    }
  }

  Future<void> _submitApplication() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedLanguages.isEmpty || _selectedSpecs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least 1 language and 1 specialization.')),
      );
      return;
    }

    final state = context.read<AstrologerState>();
    await state.registerAstrologer({
      'name': _nameCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'password': _passwordCtrl.text,
      'otp': _otpCtrl.text.trim().isEmpty ? null : _otpCtrl.text.trim(),
      'dob': _dobCtrl.text.trim(),
      'gender': _gender,
      'city': _cityCtrl.text.trim(),
      'languages': _selectedLanguages,
      'specializations': _selectedSpecs,
      'experience_years': int.tryParse(_expCtrl.text.trim()) ?? 5,
      'bio': _bioCtrl.text.trim(),
      'price_per_min': int.tryParse(_chatRateCtrl.text.trim()) ?? 30,
      'call_rate_per_minute': int.tryParse(_callRateCtrl.text.trim()) ?? 45,
      'video_price_per_min': int.tryParse(_videoRateCtrl.text.trim()) ?? 60,
      'gov_id_number': _govIdCtrl.text.trim(),
      'pan_number': _panCtrl.text.trim().toUpperCase(),
      'bank_account_name': _bankNameCtrl.text.trim(),
      'bank_account_number': _bankAccCtrl.text.trim(),
      'bank_ifsc': _bankIfscCtrl.text.trim().toUpperCase(),
      if (_photoAttached)
        'avatar_base64': base64Encode(utf8.encode('ACHARYA_AVATAR_${_nameCtrl.text.trim()}')),
      if (_govDocAttached)
        'gov_id_doc_base64': base64Encode(utf8.encode('GOV_ID_${_govIdCtrl.text.trim()}')),
      if (_certDocAttached)
        'cert_doc_base64': base64Encode(utf8.encode('CERT_${_nameCtrl.text.trim()}')),
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 76),
          ),
          SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthenticationHeader(
                      title: 'Join Swami Astro',
                      subtitle:
                          'Complete your Acharya partner profile, KYC documents, and bank settlement details.',
                      onBack: widget.onOpenLogin,
                      trailing: TextButton(
                        onPressed: widget.onOpenLogin,
                        child: const Text(
                          'Log In',
                          style: TextStyle(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          _SectionHeader(
                            step: '1',
                            title: 'Personal & Contact Details',
                            subtitle: 'Basic identity for your verified Swami Astro profile.',
                          ),
                          const SizedBox(height: 12),
                          _FormCard(
                            children: [
                              Row(
                                children: [
                                  const AstroAvatarImage(name: 'Acharya Meera', size: 56),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Profile Photograph',
                                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _photoAttached
                                              ? 'Portrait attached and ready for KYC review'
                                              : 'Attach clear Acharya portrait for listing card',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        setState(() => _photoAttached = !_photoAttached),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _photoAttached
                                          ? AppColors.success
                                          : AppColors.primaryOrange,
                                      side: BorderSide(
                                        color: _photoAttached
                                            ? AppColors.success
                                            : AppColors.primaryOrange,
                                      ),
                                    ),
                                    child: Text(_photoAttached ? 'Attached ✓' : 'Upload'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name (with Title)',
                                  hintText: 'e.g. Acharya Raghavendra',
                                ),
                                validator: (v) =>
                                    (v ?? '').trim().length < 2 ? 'Enter full name' : null,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _phoneCtrl,
                                      keyboardType: TextInputType.phone,
                                      decoration: const InputDecoration(
                                        labelText: 'Mobile (+91)',
                                        hintText: '9876501122',
                                      ),
                                      validator: (v) =>
                                          (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                                              ? 'Invalid mobile'
                                              : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: _sendVerificationOtp,
                                    child: Text(_otpSent ? 'Resend' : 'Send OTP'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _otpCtrl,
                                keyboardType: TextInputType.number,
                                maxLength: 4,
                                decoration: const InputDecoration(
                                  labelText: 'OTP Verification Code (Demo 1234)',
                                  hintText: '1234',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  hintText: 'acharya@example.com',
                                ),
                                validator: (v) =>
                                    !(v ?? '').contains('@') ? 'Enter valid email' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscurePassword = !_obscurePassword),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                    (v ?? '').length < 6 ? 'Minimum 6 characters' : null,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _dobCtrl,
                                      readOnly: true,
                                      onTap: _pickDob,
                                      decoration: const InputDecoration(
                                        labelText: 'Date of Birth',
                                        suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _cityCtrl,
                                      decoration: const InputDecoration(labelText: 'Current City'),
                                      validator: (v) =>
                                          (v ?? '').trim().isEmpty ? 'City required' : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                children: ['Male', 'Female', 'Other'].map((g) {
                                  final active = _gender == g;
                                  return ChoiceChip(
                                    label: Text(g),
                                    selected: active,
                                    selectedColor: AppColors.primaryOrange,
                                    labelStyle: TextStyle(
                                      color: active ? Colors.white : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) => setState(() => _gender = g),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _SectionHeader(
                            step: '2',
                            title: 'Astrology Expertise & Pricing',
                            subtitle: 'Set your specializations, languages & per-minute rates.',
                          ),
                          const SizedBox(height: 12),
                          _FormCard(
                            children: [
                              const Text(
                                'Languages Known',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: _allLanguages.map((lang) {
                                  final selected = _selectedLanguages.contains(lang);
                                  return FilterChip(
                                    label: Text(lang),
                                    selected: selected,
                                    selectedColor: AppColors.lightOrange,
                                    checkmarkColor: AppColors.primaryOrange,
                                    onSelected: (val) {
                                      setState(() {
                                        if (val) {
                                          _selectedLanguages.add(lang);
                                        } else {
                                          _selectedLanguages.remove(lang);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Astrology Specializations',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: _allSpecs.map((spec) {
                                  final selected = _selectedSpecs.contains(spec);
                                  return FilterChip(
                                    label: Text(spec),
                                    selected: selected,
                                    selectedColor: AppColors.lightOrange,
                                    checkmarkColor: AppColors.primaryOrange,
                                    onSelected: (val) {
                                      setState(() {
                                        if (val) {
                                          _selectedSpecs.add(spec);
                                        } else {
                                          _selectedSpecs.remove(spec);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _expCtrl,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Years of Experience'),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _bioCtrl,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Short Professional Bio (min 20 chars)',
                                  hintText:
                                      'Describe your Vedic lineage, Parampara & consultation approach...',
                                ),
                                validator: (v) => (v ?? '').trim().length < 20
                                    ? 'Please enter at least 20 characters'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _chatRateCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'Chat ₹/min'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _callRateCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'Call ₹/min'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _videoRateCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'Video ₹/min'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _SectionHeader(
                            step: '3',
                            title: 'KYC Documents & Bank Payout Details',
                            subtitle: 'Mandatory verification before accepting paid consultations.',
                          ),
                          const SizedBox(height: 12),
                          _FormCard(
                            children: [
                              TextFormField(
                                controller: _govIdCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Government ID (Aadhaar / Passport No.)',
                                ),
                                validator: (v) =>
                                    (v ?? '').trim().length < 4 ? 'Gov ID required' : null,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          setState(() => _govDocAttached = !_govDocAttached),
                                      icon: Icon(
                                        _govDocAttached
                                            ? Icons.check_circle
                                            : Icons.upload_file_rounded,
                                        color: _govDocAttached
                                            ? AppColors.success
                                            : AppColors.primaryOrange,
                                      ),
                                      label: Text(_govDocAttached ? 'Gov ID Attached' : 'Gov ID Scan'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          setState(() => _certDocAttached = !_certDocAttached),
                                      icon: Icon(
                                        _certDocAttached
                                            ? Icons.check_circle
                                            : Icons.school_outlined,
                                        color: _certDocAttached
                                            ? AppColors.success
                                            : AppColors.primaryOrange,
                                      ),
                                      label:
                                          Text(_certDocAttached ? 'Cert Attached' : 'Jyotish Cert'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _panCtrl,
                                textCapitalization: TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: 'PAN Number',
                                  hintText: 'ABCDE1234F',
                                ),
                                validator: (v) =>
                                    (v ?? '').trim().length < 6 ? 'Valid PAN required' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _bankNameCtrl,
                                decoration:
                                    const InputDecoration(labelText: 'Bank Account Holder Name'),
                                validator: (v) =>
                                    (v ?? '').trim().length < 2 ? 'Account name required' : null,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: TextFormField(
                                      controller: _bankAccCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Bank Account Number',
                                      ),
                                      validator: (v) => (v ?? '').trim().length < 6
                                          ? 'Valid account no. required'
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: _bankIfscCtrl,
                                      textCapitalization: TextCapitalization.characters,
                                      decoration: const InputDecoration(labelText: 'IFSC Code'),
                                      validator: (v) => (v ?? '').trim().length < 6
                                          ? 'Valid IFSC required'
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (state.lastError != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              state.lastError!,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          PrimaryGradientButton(
                            pill: true,
                            label: 'Submit Acharya Application',
                            loading: state.loading,
                            icon: Icons.verified_outlined,
                            onPressed: _submitApplication,
                          ),
                        ],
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
}

class VerificationStatusScreen extends StatefulWidget {
  const VerificationStatusScreen({super.key});

  @override
  State<VerificationStatusScreen> createState() => _VerificationStatusScreenState();
}

class _VerificationStatusScreenState extends State<VerificationStatusScreen> {
  final _govIdCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  bool _showResubmitForm = false;

  @override
  void dispose() {
    _govIdCtrl.dispose();
    _panCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();
    final astro = state.profile;
    final status = astro?.verificationStatus ?? 'under_review';
    final isRejected = status == 'rejected';
    final isSubmitted = status == 'submitted';

    final statusColor = isRejected
        ? AppColors.error
        : (status == 'approved' ? AppColors.success : AppColors.warning);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuthTempleFooter(height: 78),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthenticationHeader(
                    title: 'Acharya Verification Status',
                    subtitle: 'Only KYC-approved Acharyas can receive live consultations.',
                    trailing: IconButton(
                      onPressed: state.logout,
                      icon: const Icon(Icons.logout_rounded, color: AppColors.primaryOrange),
                      tooltip: 'Logout',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppTheme.cardAmbientShadow,
                          ),
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/images/auth/03-kundli-book-diya.png',
                                height: 108,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  isRejected
                                      ? 'Action Required: Rejected'
                                      : (isSubmitted
                                          ? 'Application Submitted'
                                          : 'Application Under Review'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                astro?.verificationNote ??
                                    'Only KYC-approved Acharyas can toggle Online status and receive customer audio, video & chat consultations.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _VerificationStepRow(
                                title: 'Application Submitted',
                                subtitle: '${astro?.name ?? 'Acharya'} • ${astro?.city ?? 'India'}',
                                done: true,
                              ),
                              _VerificationStepRow(
                                title: 'Document & Jyotish Screening',
                                subtitle:
                                    'Gov ID (${astro?.govIdNumber ?? 'Submitted'}) & PAN (${astro?.panNumber ?? '-'})',
                                done: status == 'under_review' || status == 'approved',
                                active: status == 'under_review',
                              ),
                              _VerificationStepRow(
                                title: 'Approved for Consultations',
                                subtitle:
                                    'Unlocks Live Dashboard, Calls, Chat & Bank Payouts',
                                done: status == 'approved',
                                failed: isRejected,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryGradientButton(
                          pill: true,
                          label: 'Check Approval Status',
                          icon: Icons.refresh_rounded,
                          loading: state.loading,
                          onPressed: state.refreshVerificationStatus,
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            _govIdCtrl.text = astro?.govIdNumber ?? '';
                            _panCtrl.text = astro?.panNumber ?? '';
                            setState(() => _showResubmitForm = !_showResubmitForm);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryOrange,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.primaryOrange),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Resubmit KYC Documents'),
                        ),
                        if (_showResubmitForm) ...[
                          const SizedBox(height: 14),
                          _FormCard(
                            children: [
                              TextField(
                                controller: _govIdCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Updated Government ID Number',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _panCtrl,
                                decoration: const InputDecoration(labelText: 'Updated PAN Number'),
                              ),
                              const SizedBox(height: 12),
                              PrimaryGradientButton(
                                pill: true,
                                label: 'Upload & Resubmit',
                                loading: state.loading,
                                onPressed: () async {
                                  final ok = await state.resubmitVerification({
                                    if (_govIdCtrl.text.trim().isNotEmpty)
                                      'gov_id_number': _govIdCtrl.text.trim(),
                                    if (_panCtrl.text.trim().isNotEmpty)
                                      'pan_number': _panCtrl.text.trim().toUpperCase(),
                                    'gov_id_doc_base64':
                                        base64Encode(utf8.encode('RESUBMITTED_DOC')),
                                  });
                                  if (!context.mounted) return;
                                  if (ok) {
                                    setState(() => _showResubmitForm = false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('KYC documents resubmitted for review.'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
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

class _VerificationStepRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool done;
  final bool active;
  final bool failed;

  const _VerificationStepRow({
    required this.title,
    required this.subtitle,
    this.done = false,
    this.active = false,
    this.failed = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = failed
        ? AppColors.error
        : (done ? AppColors.success : (active ? AppColors.primaryOrange : AppColors.textSecondary));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            failed
                ? Icons.cancel_rounded
                : (done ? Icons.check_circle_rounded : Icons.radio_button_unchecked),
            color: color,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: AppColors.primaryOrange,
          child: Text(
            step,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;

  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

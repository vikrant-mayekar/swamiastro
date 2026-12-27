import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro_acharya/screens/auth_screens.dart';
import 'package:swami_astro_acharya/screens/dashboard_shell.dart';
import 'package:swami_astro_acharya/state/astrologer_state.dart';
import 'package:swami_astro_acharya/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SwamiAstroAcharyaApp());
}

enum AcharyaAuthStage { splash, onboarding, login, register }

class SwamiAstroAcharyaApp extends StatelessWidget {
  final AstrologerState? testState;
  final AcharyaAuthStage initialStage;

  const SwamiAstroAcharyaApp({
    super.key,
    this.testState,
    this.initialStage = AcharyaAuthStage.splash,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AstrologerState>(
      create: (_) => testState ?? AstrologerState(),
      child: MaterialApp(
        title: 'Swami Astro Acharya',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        home: _AcharyaRootRouter(initialStage: initialStage),
      ),
    );
  }
}

class _AcharyaRootRouter extends StatefulWidget {
  final AcharyaAuthStage initialStage;

  const _AcharyaRootRouter({required this.initialStage});

  @override
  State<_AcharyaRootRouter> createState() => _AcharyaRootRouterState();
}

class _AcharyaRootRouterState extends State<_AcharyaRootRouter> {
  late AcharyaAuthStage _stage;

  @override
  void initState() {
    super.initState();
    _stage = widget.initialStage;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AstrologerState>();

    if (state.isAuthenticated) {
      if (state.profile != null && !state.profile!.isApproved) {
        return const VerificationStatusScreen();
      }
      return const AstrologerDashboardShell();
    }

    return switch (_stage) {
      AcharyaAuthStage.splash => AstrologerSplashScreen(
          onFinished: () => setState(() => _stage = AcharyaAuthStage.onboarding),
        ),
      AcharyaAuthStage.onboarding => AstrologerOnboardingScreen(
          onLoginTap: () => setState(() => _stage = AcharyaAuthStage.login),
          onRegisterTap: () => setState(() => _stage = AcharyaAuthStage.register),
        ),
      AcharyaAuthStage.login => AstrologerLoginScreen(
          onOpenRegister: () => setState(() => _stage = AcharyaAuthStage.register),
          onBackToOnboarding: () => setState(() => _stage = AcharyaAuthStage.onboarding),
        ),
      AcharyaAuthStage.register => AstrologerRegisterScreen(
          onOpenLogin: () => setState(() => _stage = AcharyaAuthStage.login),
        ),
    };
  }
}

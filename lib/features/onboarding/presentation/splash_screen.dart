import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// HCI-enhanced Splash Screen with smooth entrance animations, pulsing brand halo,
/// real-time system status feedback, and secure route determination.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoAnimController;
  late final AnimationController _textAnimController;
  late final AnimationController _pulseAnimController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textFade;
  late final Animation<double> _pulseGlow;

  String _statusFeedback = 'Initializing Secure Keystore...';

  @override
  void initState() {
    super.initState();

    // 1. Logo scale & fade entrance
    _logoAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = CurvedAnimation(
      parent: _logoAnimController,
      curve: Curves.easeOutBack,
    );
    _logoFade = CurvedAnimation(
      parent: _logoAnimController,
      curve: Curves.easeIn,
    );

    // 2. Text slide & fade entrance
    _textAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textAnimController,
      curve: Curves.easeOutCubic,
    ));
    _textFade = CurvedAnimation(
      parent: _textAnimController,
      curve: Curves.easeIn,
    );

    // 3. Ambient pulsing glow behind logo
    _pulseAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    unawaited(_pulseAnimController.repeat(reverse: true));
    _pulseGlow = Tween<double>(begin: 16, end: 32).animate(
      CurvedAnimation(
        parent: _pulseAnimController,
        curve: Curves.easeInOut,
      ),
    );

    _startAnimations();
    unawaited(_initializeAndNavigate());
  }

  void _startAnimations() {
    unawaited(_logoAnimController.forward());
    unawaited(
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          unawaited(_textAnimController.forward());
        }
      }),
    );
  }

  @override
  void dispose() {
    _logoAnimController.dispose();
    _textAnimController.dispose();
    _pulseAnimController.dispose();
    super.dispose();
  }

  Future<void> _initializeAndNavigate() async {
    final startTime = DateTime.now();

    // HCI System Status Step 1
    if (mounted) {
      setState(() => _statusFeedback = 'Verifying Encryption & Tokens...');
    }

    // Check stored user session status
    await ref.read(authControllerProvider.notifier).checkAuthStatus();
    final tokenStorage = ref.read(tokenStorageProvider);
    final onboardingDone = await tokenStorage.isOnboardingCompleted();

    // HCI System Status Step 2
    if (mounted) {
      setState(() => _statusFeedback = 'Preparing Clinical Environment...');
    }

    // Enforce minimum 1.8s splash duration for smooth branding transition
    final elapsed = DateTime.now().difference(startTime);
    if (elapsed < const Duration(milliseconds: 1800)) {
      await Future<void>.delayed(
        Duration(milliseconds: 1800 - elapsed.inMilliseconds),
      );
    }

    if (!mounted) return;

    final authState = ref.read(authControllerProvider);

    if (authState is Authenticated) {
      context.go('/home');
    } else if (!onboardingDone) {
      context.go('/onboarding');
    } else {
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0B131E), const Color(0xFF111C2A)]
                : [const Color(0xFF002654), const Color(0xFF0B3C78)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Animated Brand Logo Container
              Center(
                child: AnimatedBuilder(
                  animation: _pulseAnimController,
                  builder: (context, child) {
                    return ScaleTransition(
                      scale: _logoScale,
                      child: FadeTransition(
                        opacity: _logoFade,
                        child: Container(
                          width: 108,
                          height: 108,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: vitality.brandCyan.withValues(alpha: 0.35),
                                blurRadius: _pulseGlow.value,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: AppAssets.logoWidget(isDark: true, height: 68),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Animated Text (Title & Tagline)
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        'HealthDastaan',
                        style: textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Personal Health Record & Mental Health Intelligence',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // HCI System Status Feedback & Spinner
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  valueColor: AlwaysStoppedAnimation<Color>(vitality.brandCyan),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _statusFeedback,
                  key: ValueKey<String>(_statusFeedback),
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

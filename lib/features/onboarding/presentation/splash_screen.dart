import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Modern HCI-enhanced Splash Screen with light white pattern background,
/// smooth logo entrance, real-time status feedback, and secure route determination.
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
    _pulseGlow = Tween<double>(begin: 12, end: 28).animate(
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
    final colorScheme = Theme.of(context).colorScheme;

    final textColor = isDark ? Colors.white : vitality.brandPrimary;
    final subtitleColor = isDark ? Colors.white.withValues(alpha: 0.8) : colorScheme.outline;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Canvas
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF0B131E), const Color(0xFF111C2A)]
                    : [const Color(0xFFFFFFFF), const Color(0xFFF7F9FF), const Color(0xFFEDF4FF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Geometric Pattern Painter
          Positioned.fill(
            child: CustomPaint(
              painter: _ClinicalPatternPainter(
                isDark: isDark,
                brandColor: vitality.brandPrimary,
              ),
            ),
          ),

          // Foreground Main Content Column
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Animated Brand Logo Container with Halo Glow
                Center(
                  child: AnimatedBuilder(
                    animation: _pulseAnimController,
                    builder: (context, child) {
                      return ScaleTransition(
                        scale: _logoScale,
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF162436) : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? vitality.brandCyan.withValues(alpha: 0.3)
                                    : vitality.brandPrimary.withValues(alpha: 0.12),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? vitality.brandCyan.withValues(alpha: 0.3)
                                      : vitality.brandPrimary.withValues(alpha: 0.12),
                                  blurRadius: _pulseGlow.value,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: AppAssets.logoWidget(isDark: isDark, height: 68),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Animated Title & Tagline
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textFade,
                    child: Column(
                      children: [
                        Text(
                          'HealthDastaan',
                          style: textTheme.displaySmall?.copyWith(
                            color: textColor,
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
                              color: subtitleColor,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),

                // HCI Progress Spinner & System Status Message
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? vitality.brandCyan : vitality.brandPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _statusFeedback,
                    key: ValueKey<String>(_statusFeedback),
                    style: textTheme.labelSmall?.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter rendering subtle geometric vitality circles and grid lines in background.
class _ClinicalPatternPainter extends CustomPainter {
  const _ClinicalPatternPainter({
    required this.isDark,
    required this.brandColor,
  });

  final bool isDark;
  final Color brandColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.03)
          : brandColor.withValues(alpha: 0.04)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height * 0.42);

    for (var r = 60.0; r <= 360.0; r += 60.0) {
      canvas.drawCircle(center, r, ringPaint);
    }

    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.02)
          : brandColor.withValues(alpha: 0.03)
      ..strokeWidth = 0.8;

    const step = 40.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ClinicalPatternPainter oldDelegate) {
    return oldDelegate.isDark != isDark || oldDelegate.brandColor != brandColor;
  }
}

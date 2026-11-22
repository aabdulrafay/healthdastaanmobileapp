import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';

/// 3-Screen Onboarding Flow with PageView, dot indicators, Skip, Next, & Get Started buttons.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Your Health Record, Always With You',
      'subtitle': 'Keep all your medical history, vitals, and diagnostic lab reports in one secure place.',
      'icon': Icons.auto_stories_rounded,
      'badge': 'UNIFIED PHR',
      'accentColor': AppTheme.brandOceanicBlue,
    },
    {
      'title': 'Share With Consent',
      'subtitle': 'You hold absolute control over who can access your personal health data with zero unauthorized sharing.',
      'icon': Icons.shield_outlined,
      'badge': 'ABSOLUTE PRIVACY',
      'accentColor': AppTheme.brandCyan,
    },
    {
      'title': 'Smart Mental Health Support',
      'subtitle': 'Track mood, get proactive insights, and connect with verified mental health specialists when you need help.',
      'icon': Icons.psychology_rounded,
      'badge': 'PROACTIVE INTELLIGENCE',
      'accentColor': AppTheme.brandEmerald,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboardingAndProceed() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.setOnboardingCompleted();
    if (mounted) {
      context.go('/auth/login');
    }
  }

  Future<void> _onNextPressed() async {
    if (_currentPage < _pages.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      await _completeOnboardingAndProceed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => unawaited(_completeOnboardingAndProceed()),
            child: Text(
              'Skip',
              style: textTheme.labelLarge?.copyWith(
                color: vitality.brandCyan,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        // Onboarding Page Card
                        ClinicalCard(
                          telemetryState: ClinicalTelemetryState.monitoring,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: (page['accentColor'] as Color).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  page['icon'] as IconData,
                                  size: 52,
                                  color: page['accentColor'] as Color,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ClinicalStatusChip(
                                label: page['badge'] as String,
                                type: ClinicalChipType.normal,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                page['title'] as String,
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                page['subtitle'] as String,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.outline,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Navigation Controls & Dot Indicators
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Smooth Dot Indicators
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? vitality.brandCyan
                              : colorScheme.outline.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  // Primary Next / Get Started Button
                  ElevatedButton(
                    onPressed: _onNextPressed,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      minimumSize: const Size(120, 44),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Mental Health & Affective Wellness Portal with PHQ-9 Depression and GAD-7 Anxiety Screenings.
/// Features a calm, step-by-step HCI questionnaire flow with instant score interpretation and crisis support.
class MentalHealthTabScreen extends StatefulWidget {
  const MentalHealthTabScreen({super.key});

  @override
  State<MentalHealthTabScreen> createState() => _MentalHealthTabScreenState();
}

class _MentalHealthTabScreenState extends State<MentalHealthTabScreen> {
  int _activeView = 0; // 0: Overview & Wellness Index, 1: PHQ-9, 2: GAD-7

  // Questionnaire state
  bool _isAssessmentActive = false;
  int _currentQuestionIndex = 0;
  List<int?> _userAnswers = [];
  bool _isCompleted = false;

  // Standard PHQ-9 Clinical Questions
  static const List<String> _phq9Questions = [
    'Little interest or pleasure in doing things?',
    'Feeling down, depressed, or hopeless?',
    'Trouble falling or staying asleep, or sleeping too much?',
    'Feeling tired or having little energy?',
    'Poor appetite or overeating?',
    'Feeling bad about yourself — or that you are a failure or have let yourself or your family down?',
    'Trouble concentrating on things, such as reading the newspaper or watching television?',
    'Moving or speaking so slowly that other people could have noticed? Or the opposite — being so fidgety or restless that you have been moving around a lot more than usual?',
    'Thoughts that you would be better off dead, or of hurting yourself in some way?',
  ];

  // Standard GAD-7 Clinical Questions
  static const List<String> _gad7Questions = [
    'Feeling nervous, anxious, or on edge?',
    'Not being able to stop or control worrying?',
    'Worrying too much about different things?',
    'Trouble relaxing?',
    'Being so restless that it is hard to sit still?',
    'Becoming easily annoyed or irritable?',
    'Feeling afraid, as if something awful might happen?',
  ];

  static const List<String> _answerOptions = [
    'Not at all (0)',
    'Several days (1)',
    'More than half the days (2)',
    'Nearly every day (3)',
  ];

  List<String> get _currentQuestions => _activeView == 1 ? _phq9Questions : _gad7Questions;

  void _startAssessment(int surveyType) {
    setState(() {
      _activeView = surveyType; // 1: PHQ-9, 2: GAD-7
      _isAssessmentActive = true;
      _currentQuestionIndex = 0;
      _isCompleted = false;
      _userAnswers = List<int?>.filled(_currentQuestions.length, null);
    });
  }

  void _resetAssessment() {
    setState(() {
      _isAssessmentActive = false;
      _currentQuestionIndex = 0;
      _isCompleted = false;
      _activeView = 0;
    });
  }

  int get _totalScore {
    return _userAnswers.fold(0, (sum, val) => sum + (val ?? 0));
  }

  String get _scoreSeverityLabel {
    final score = _totalScore;
    if (_activeView == 1) {
      // PHQ-9 Scoring
      if (score <= 4) return 'Minimal Depression (0–4)';
      if (score <= 9) return 'Mild Depression (5–9)';
      if (score <= 14) return 'Moderate Depression (10–14)';
      if (score <= 19) return 'Moderately Severe Depression (15–19)';
      return 'Severe Depression (20–27)';
    } else {
      // GAD-7 Scoring
      if (score <= 4) return 'Minimal Anxiety (0–4)';
      if (score <= 9) return 'Mild Anxiety (5–9)';
      if (score <= 14) return 'Moderate Anxiety (10–14)';
      return 'Severe Anxiety (15–21)';
    }
  }

  ClinicalChipType get _severityChipType {
    final score = _totalScore;
    if (score <= 4) return ClinicalChipType.normal;
    if (score <= 9) return ClinicalChipType.review;
    return ClinicalChipType.urgent;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabMentalHealth),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Always Visible Crisis Support Helpline Banner
          AppCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            child: Row(
              children: [
                Icon(Icons.phone_in_talk_rounded, color: vitality.brandPrimary, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '24/7 Crisis Support Line',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Need urgent support? Call Umang Helpline 0800-22444 or 1122.',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Overview View (When not in questionnaire mode)
          if (!_isAssessmentActive) ...[
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.psychology_rounded, color: vitality.brandCyan, size: 28),
                      ),
                      const AppStatusBadge(
                        label: 'Clinical Intelligence',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Affective Wellness & Clinical Screenings',
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Standardized clinical questionnaires (PHQ-9 & GAD-7) designed to track mood trends and support early intervention.',
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Wellness Score Summary
            const ClinicalVitalsTracker(
              label: 'Affective Wellness Index',
              value: '84',
              unit: '/ 100',
              progress: 0.84,
              icon: Icons.mood_rounded,
              statusText: 'Optimal & Stable',
            ),
            const SizedBox(height: 24),

            // Assessment Cards
            const AppSectionHeader(
              title: 'Clinical Assessment Tools',
              subtitle: 'Validated psychological evaluation surveys',
            ),

            // PHQ-9 Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('PHQ-9 Depression Scale', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const AppStatusBadge(label: '9 Questions • 2 Mins'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Evaluates interest, energy, sleep, and mood severity over the past 2 weeks.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                  ),
                  const SizedBox(height: 14),
                  AppPrimaryButton(
                    onPressed: () => _startAssessment(1),
                    label: 'Start PHQ-9 Assessment',
                    icon: Icons.play_arrow_rounded,
                    height: 44,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // GAD-7 Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('GAD-7 Anxiety Scale', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const AppStatusBadge(label: '7 Questions • 2 Mins'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Measures nervousness, worry, restlessness, and anxiety over the past 2 weeks.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                  ),
                  const SizedBox(height: 14),
                  AppSecondaryButton(
                    onPressed: () => _startAssessment(2),
                    label: 'Start GAD-7 Assessment',
                    icon: Icons.play_arrow_rounded,
                    height: 44,
                  ),
                ],
              ),
            ),
          ],

          // Active Questionnaire Step Wizard
          if (_isAssessmentActive && !_isCompleted) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _activeView == 1 ? 'PHQ-9 Assessment' : 'GAD-7 Assessment',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _resetAssessment,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Progress Bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentQuestionIndex + 1) / _currentQuestions.length,
                            minHeight: 6,
                            backgroundColor: colorScheme.surfaceContainerHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(vitality.brandCyan),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_currentQuestionIndex + 1}/${_currentQuestions.length}',
                        style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Over the last 2 weeks, how often have you been bothered by:',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                  ),
                  const SizedBox(height: 8),

                  // Question Text
                  Text(
                    _currentQuestions[_currentQuestionIndex],
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                  ),
                  const SizedBox(height: 20),

                  // Answer Options
                  Column(
                    children: List.generate(4, (index) {
                      final isSelected = _userAnswers[_currentQuestionIndex] == index;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _userAnswers[_currentQuestionIndex] = index;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? vitality.brandPrimary.withValues(alpha: 0.12) : colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? vitality.brandPrimary : colorScheme.outline.withValues(alpha: 0.3),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                  color: isSelected ? vitality.brandPrimary : colorScheme.outline,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _answerOptions[index],
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                      color: isSelected ? vitality.brandPrimary : colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),

                  // Navigation Controls
                  Row(
                    children: [
                      if (_currentQuestionIndex > 0)
                        OutlinedButton(
                          onPressed: () => setState(() => _currentQuestionIndex--),
                          child: const Text('Back'),
                        ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: _userAnswers[_currentQuestionIndex] == null
                            ? null
                            : () {
                                if (_currentQuestionIndex < _currentQuestions.length - 1) {
                                  setState(() => _currentQuestionIndex++);
                                } else {
                                  setState(() => _isCompleted = true);
                                }
                              },
                        child: Text(
                          _currentQuestionIndex == _currentQuestions.length - 1 ? 'Complete Assessment' : 'Continue',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Results View
          if (_isAssessmentActive && _isCompleted) ...[
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _activeView == 1 ? 'PHQ-9 Screening Results' : 'GAD-7 Screening Results',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      AppStatusBadge(
                        label: 'Total Score: $_totalScore',
                        type: _severityChipType,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Clinical Classification:', style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
                        const SizedBox(height: 2),
                        Text(
                          _scoreSeverityLabel,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: vitality.brandPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Note: This automated screening is an educational self-check and does not replace formal clinical diagnosis by a licensed psychiatrist or psychologist.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _resetAssessment,
                        child: const Text('Return to Portal'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _startAssessment(_activeView);
                          },
                          child: const Text('Retake Assessment', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

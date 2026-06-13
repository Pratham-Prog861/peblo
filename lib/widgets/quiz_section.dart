// ignore_for_file: deprecated_member_use
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_strings.dart';
import '../features/quiz/quiz_state.dart';
import '../features/story/story_state.dart';

class QuizSection extends ConsumerStatefulWidget {
  const QuizSection({super.key});

  @override
  ConsumerState<QuizSection> createState() => _QuizSectionState();
}

class _QuizSectionState extends ConsumerState<QuizSection> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizStateProvider);

    // Listen for completion to trigger confetti
    ref.listen<QuizState>(quizStateProvider, (previous, next) {
      if (next.hasCompleted && !(previous?.hasCompleted ?? false)) {
        _confettiController.play();
      }
    });

    if (!quizState.isVisible || quizState.quiz == null) {
      return const SizedBox.shrink();
    }

    final quiz = quizState.quiz!;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Confetti Shooter
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AppColors.primaryPurple,
              AppColors.primaryPink,
              AppColors.accentTeal,
              AppColors.brightYellow,
              Colors.green,
            ],
            numberOfParticles: 25,
            gravity: 0.15,
          ),
        ),

        // Main Quiz UI Card with Slide-Up and Fade-In on reveal
        Animate(
          effects: const [
            FadeEffect(duration: Duration(milliseconds: 600)),
            SlideEffect(
              begin: Offset(0, 0.2),
              end: Offset(0, 0),
              duration: Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
            // The shake animation is keyed to the incorrect attempts count.
            // When attempts increment, the entire card will shake.
            child: Animate(
              key: ValueKey(quizState.attempts),
              effects: quizState.attempts > 0 &&
                      quizState.validationState == QuizValidationState.incorrect
                  ? [
                      const ShakeEffect(
                        duration: Duration(milliseconds: 500),
                        hz: 7,
                        offset: Offset(12, 0),
                      )
                    ]
                  : [],
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _getBorderColor(quizState),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _getShadowColor(quizState),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header label
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.quiz_rounded,
                                color: AppColors.primaryPurple,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Quick Quiz!',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                        if (quizState.attempts > 0 && !quizState.hasCompleted)
                          Text(
                            'Attempt: ${quizState.attempts}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textLight,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Success Card or Normal Quiz Question
                    if (quizState.hasCompleted)
                      _buildSuccessCard()
                    else ...[
                      // The Question
                      Text(
                        quiz.question,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Dynamic Options List utilizing ListView.builder
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: quiz.options.length,
                        itemBuilder: (context, index) {
                          final option = quiz.options[index];
                          final isSelected = quizState.selectedOption == option;
                          final isWrongSelection = isSelected &&
                              quizState.validationState ==
                                  QuizValidationState.incorrect;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _buildOptionButton(
                              option: option,
                              prefix: String.fromCharCode(65 + index), // A, B, C, D...
                              isSelected: isSelected,
                              isWrong: isWrongSelection,
                              onTap: () =>
                                  ref.read(quizStateProvider.notifier).selectOption(option),
                            ),
                          );
                        },
                      ),

                      // Try again message if incorrect
                      if (quizState.validationState == QuizValidationState.incorrect &&
                          quizState.feedbackMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            quizState.feedbackMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.wrongRed,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton({
    required String option,
    required String prefix,
    required bool isSelected,
    required bool isWrong,
    required VoidCallback onTap,
  }) {
    Color btnBgColor = Colors.white;
    Color borderCol = Colors.grey.shade200;
    Color textColor = AppColors.textDark;
    Color prefixBgColor = AppColors.primaryPurple.withOpacity(0.08);
    Color prefixTextColor = AppColors.primaryPurple;

    if (isSelected) {
      if (isWrong) {
        btnBgColor = AppColors.wrongRed.withOpacity(0.08);
        borderCol = AppColors.wrongRed;
        textColor = AppColors.wrongRed;
        prefixBgColor = AppColors.wrongRed.withOpacity(0.2);
        prefixTextColor = AppColors.wrongRed;
      } else {
        btnBgColor = AppColors.primaryPurple.withOpacity(0.08);
        borderCol = AppColors.primaryPurple;
        textColor = AppColors.primaryPurple;
        prefixBgColor = AppColors.primaryPurple.withOpacity(0.2);
        prefixTextColor = AppColors.primaryPurple;
      }
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: btnBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderCol,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          children: [
            // Letter Bubble (e.g. A, B, C)
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: prefixBgColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                prefix,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: prefixTextColor,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Option Text
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Animate(
      effects: const [
        ScaleEffect(
          begin: Offset(0.8, 0.8),
          end: Offset(1.0, 1.0),
          duration: Duration(milliseconds: 500),
          curve: Curves.elasticOut,
        )
      ],
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'AMAZING!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppColors.correctGreen,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You helped Pip find his gear!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              ref.read(quizStateProvider.notifier).resetQuiz();
              ref.read(storyStateProvider.notifier).stopReading();
            },
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Read Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              elevation: 4,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBorderColor(QuizState state) {
    if (state.hasCompleted) return AppColors.correctGreen;
    if (state.validationState == QuizValidationState.incorrect) return AppColors.wrongRed;
    return AppColors.primaryPurple.withOpacity(0.15);
  }

  Color _getShadowColor(QuizState state) {
    if (state.hasCompleted) return AppColors.correctGreen.withOpacity(0.12);
    if (state.validationState == QuizValidationState.incorrect) return AppColors.wrongRed.withOpacity(0.1);
    return AppColors.primaryPurple.withOpacity(0.06);
  }
}

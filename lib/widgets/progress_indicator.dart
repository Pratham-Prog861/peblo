import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_strings.dart';
import '../features/quiz/quiz_state.dart';
import '../features/story/story_state.dart';

class LearningJourneyProgress extends ConsumerWidget {
  const LearningJourneyProgress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyState = ref.watch(storyStateProvider);
    final quizState = ref.watch(quizStateProvider);

    // Step 1: Story status
    final bool isStoryCompleted = storyState.audioState == AudioState.completed || quizState.isVisible;
    final bool isStoryActive = storyState.audioState == AudioState.preparing || 
                              storyState.audioState == AudioState.playing || 
                              storyState.audioState == AudioState.idle && !isStoryCompleted;

    // Step 2: Quiz status
    final bool isQuizCompleted = quizState.hasCompleted;
    final bool isQuizActive = quizState.isVisible && !isQuizCompleted;

    // Step 3: Reward status
    final bool isRewardActive = quizState.hasCompleted;

    // Line completions
    final bool line1Completed = isStoryCompleted;
    final bool line2Completed = isQuizCompleted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryPurple.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Step 1: Story
          _buildStepNode(
            label: 'Story',
            emoji: '📖',
            isActive: isStoryActive,
            isCompleted: isStoryCompleted,
            activeColor: AppColors.primaryPurple,
          ),
          
          // Line 1
          Expanded(
            child: _buildPathLine(isCompleted: line1Completed, activeColor: AppColors.primaryPurple),
          ),
          
          // Step 2: Quiz
          _buildStepNode(
            label: 'Quiz',
            emoji: '❓',
            isActive: isQuizActive,
            isCompleted: isQuizCompleted,
            activeColor: AppColors.primaryPink,
          ),
          
          // Line 2
          Expanded(
            child: _buildPathLine(isCompleted: line2Completed, activeColor: AppColors.accentTeal),
          ),
          
          // Step 3: Reward
          _buildStepNode(
            label: 'Reward',
            emoji: '🎉',
            isActive: isRewardActive,
            isCompleted: false, // Reward is the final step
            activeColor: AppColors.correctGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildStepNode({
    required String label,
    required String emoji,
    required bool isActive,
    required bool isCompleted,
    required Color activeColor,
  }) {
    Color nodeColor;
    Color borderCol;
    double scale = isActive ? 1.15 : 1.0;

    if (isCompleted) {
      nodeColor = AppColors.correctGreen.withOpacity(0.12);
      borderCol = AppColors.correctGreen;
    } else if (isActive) {
      nodeColor = activeColor.withOpacity(0.15);
      borderCol = activeColor;
    } else {
      nodeColor = Colors.grey.shade50;
      borderCol = Colors.grey.shade200;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: nodeColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderCol,
                width: isActive ? 3.0 : 2.0,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: activeColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: isCompleted
                ? const Icon(
                    Icons.check_rounded,
                    color: AppColors.correctGreen,
                    size: 26,
                  )
                : Text(
                    emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.w600,
            color: isCompleted 
                ? AppColors.correctGreen 
                : (isActive ? activeColor : AppColors.textLight),
          ),
        ),
      ],
    );
  }

  Widget _buildPathLine({required bool isCompleted, required Color activeColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      height: 4,
      decoration: BoxDecoration(
        color: isCompleted ? activeColor : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}


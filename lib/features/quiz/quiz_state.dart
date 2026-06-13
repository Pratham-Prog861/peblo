import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../core/models/story_quiz_model.dart';
import '../../core/services/storage_service.dart';
import '../buddy/buddy_state.dart';

enum QuizValidationState {
  none,
  correct,
  incorrect
}

class QuizState {
  final QuizModel? quiz;
  final bool isVisible;
  final String? selectedOption;
  final QuizValidationState validationState;
  final int attempts;
  final String? feedbackMessage;
  final bool hasCompleted;

  const QuizState({
    this.quiz,
    this.isVisible = false,
    this.selectedOption,
    this.validationState = QuizValidationState.none,
    this.attempts = 0,
    this.feedbackMessage,
    this.hasCompleted = false,
  });

  QuizState copyWith({
    QuizModel? quiz,
    bool? isVisible,
    String? selectedOption,
    QuizValidationState? validationState,
    int? attempts,
    String? feedbackMessage,
    bool? hasCompleted,
  }) {
    return QuizState(
      quiz: quiz ?? this.quiz,
      isVisible: isVisible ?? this.isVisible,
      selectedOption: selectedOption ?? this.selectedOption,
      validationState: validationState ?? this.validationState,
      attempts: attempts ?? this.attempts,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      hasCompleted: hasCompleted ?? this.hasCompleted,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  final Ref _ref;

  QuizNotifier(this._ref) : super(const QuizState()) {
    _loadInitialQuiz();
  }

  void _loadInitialQuiz() {
    try {
      final storage = _ref.read(storageServiceProvider);
      final cachedJson = storage.getQuizJson();
      final Map<String, dynamic> decoded = jsonDecode(cachedJson);
      final quizModel = QuizModel.fromJson(decoded);
      state = state.copyWith(quiz: quizModel);
    } catch (e) {
      debugPrint('Error loading quiz: $e');
    }
  }

  /// Reveals the quiz section after narration completes.
  void revealQuiz() {
    state = state.copyWith(isVisible: true);
  }

  /// Checks the user's selected answer.
  Future<void> selectOption(String option) async {
    final quiz = state.quiz;
    if (quiz == null || state.hasCompleted) return;

    final isCorrect = option == quiz.answer;
    
    if (isCorrect) {
      // Correct answer state
      state = state.copyWith(
        selectedOption: option,
        validationState: QuizValidationState.correct,
        feedbackMessage: 'Amazing! You helped Pip find his gear!',
        hasCompleted: true,
      );
      
      // Update AI buddy state to happy
      _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.happy);
    } else {
      // Incorrect answer state
      final newAttempts = state.attempts + 1;
      state = state.copyWith(
        selectedOption: option,
        validationState: QuizValidationState.incorrect,
        feedbackMessage: 'Not quite! Pip is still searching. Try again!',
        attempts: newAttempts,
      );

      // Trigger soft vibration haptic feedback
      try {
        const channel = MethodChannel('com.peblo.storybuddy/vibration');
        await channel.invokeMethod('vibrate');
      } catch (e) {
        debugPrint('Vibration failed: $e');
      }

      // Update AI buddy state to sad
      _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.sad);
    }
  }

  /// Resets the quiz (e.g., when a new narration starts).
  void resetQuiz() {
    state = QuizState(
      quiz: state.quiz, // keep the same parsed quiz model
      isVisible: false,
      selectedOption: null,
      validationState: QuizValidationState.none,
      attempts: 0,
      feedbackMessage: null,
      hasCompleted: false,
    );
  }

  /// Updates the quiz with a new JSON string.
  Future<void> updateQuizJson(String newJson) async {
    try {
      final Map<String, dynamic> decoded = jsonDecode(newJson);
      final quizModel = QuizModel.fromJson(decoded); // validate parser
      
      // Save to cache
      await _ref.read(storageServiceProvider).saveQuizJson(newJson);
      
      // Reset state and set new model
      state = QuizState(
        quiz: quizModel,
        isVisible: false,
      );
    } catch (e) {
      debugPrint('Error updating quiz JSON: $e');
      rethrow;
    }
  }
}

/// A provider that exposes the QuizNotifier state.
final quizStateProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier(ref);
});

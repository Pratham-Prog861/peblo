import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/tts_service.dart';
import '../buddy/buddy_state.dart';
import '../quiz/quiz_state.dart';

enum AudioState {
  idle,
  preparing,
  playing,
  completed,
  error
}

class StoryState {
  final AudioState audioState;
  final String storyText;
  final String? errorMessage;
  final int wordStart;
  final int wordEnd;
  final int selectedStoryIndex;

  const StoryState({
    required this.audioState,
    required this.storyText,
    this.errorMessage,
    this.wordStart = -1,
    this.wordEnd = -1,
    this.selectedStoryIndex = 0,
  });

  StoryState copyWith({
    AudioState? audioState,
    String? storyText,
    String? errorMessage,
    int? wordStart,
    int? wordEnd,
    int? selectedStoryIndex,
  }) {
    return StoryState(
      audioState: audioState ?? this.audioState,
      storyText: storyText ?? this.storyText,
      errorMessage: errorMessage ?? this.errorMessage,
      wordStart: wordStart ?? this.wordStart ?? -1,
      wordEnd: wordEnd ?? this.wordEnd ?? -1,
      selectedStoryIndex: selectedStoryIndex ?? this.selectedStoryIndex ?? 0,
    );
  }
}

class StoryNotifier extends StateNotifier<StoryState> {
  final Ref _ref;

  StoryNotifier(this._ref)
      : super(const StoryState(
          audioState: AudioState.idle,
          storyText: '',
          selectedStoryIndex: 0,
        )) {
    _loadInitialStory();
    _setupTtsListeners();
  }

  void _loadInitialStory() {
    final storage = _ref.read(storageServiceProvider);
    final cachedIndex = storage.getSelectedStoryIndex();
    
    String storyText = storage.getStoryText();
    // Upgrade old short story cache from previous builds to our new long narratives
    if (storyText.trim() == 'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...' ||
        storyText.trim() == 'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods' ||
        storyText.isEmpty) {
      final defaultStory = AppStrings.stories[cachedIndex];
      storyText = defaultStory.text;
      storage.saveStoryText(storyText);
      storage.saveQuizJson(defaultStory.quizJson);
    }

    state = state.copyWith(
      selectedStoryIndex: cachedIndex,
      storyText: storyText,
    );
  }

  void _setupTtsListeners() {
    final tts = _ref.read(ttsServiceProvider);

    tts.onStart = () {
      state = state.copyWith(
        audioState: AudioState.playing,
        errorMessage: null,
      );
      _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.reading);
    };

    tts.onComplete = () {
      state = state.copyWith(
        audioState: AudioState.completed,
        wordStart: -1,
        wordEnd: -1,
      );
      _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.happy);
      // Automatically reveal the quiz when narration completes
      _ref.read(quizStateProvider.notifier).revealQuiz();
    };

    tts.onError = (message) {
      state = state.copyWith(
        audioState: AudioState.error,
        errorMessage: message,
      );
      _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.sad);
    };

    tts.onProgress = (text, start, end, word) {
      state = state.copyWith(
        wordStart: start,
        wordEnd: end,
      );
    };
  }

  /// Narrates the story using Text-to-Speech.
  Future<void> readMeAStory() async {
    // 1. Update state to preparing and buddy to thinking
    state = state.copyWith(
      audioState: AudioState.preparing,
      errorMessage: null,
      wordStart: -1,
      wordEnd: -1,
    );
    _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.thinking);

    // 2. Hide quiz when starting a new narration to reset states
    _ref.read(quizStateProvider.notifier).resetQuiz();

    // 3. Initiate TTS speak
    await _ref.read(ttsServiceProvider).speak(state.storyText);
  }

  /// Stops TTS and resets states.
  Future<void> stopReading() async {
    await _ref.read(ttsServiceProvider).stop();
    state = state.copyWith(
      audioState: AudioState.idle,
      wordStart: -1,
      wordEnd: -1,
    );
    _ref.read(buddyStateProvider.notifier).setBuddyState(BuddyState.idle);
  }

  /// Switches to a different story, resetting states and loading matching quiz data.
  Future<void> selectStory(int index) async {
    if (index < 0 || index >= AppStrings.stories.length) return;
    
    // Stop any current reading
    await stopReading();

    // Cache selection
    final storage = _ref.read(storageServiceProvider);
    await storage.saveSelectedStoryIndex(index);
    
    // Re-cache specific text and quiz for this story (so they persist if updated in manager)
    final story = AppStrings.stories[index];
    await storage.saveStoryText(story.text);
    await storage.saveQuizJson(story.quizJson);

    // Update local story state
    state = state.copyWith(
      selectedStoryIndex: index,
      storyText: story.text,
      audioState: AudioState.idle,
      wordStart: -1,
      wordEnd: -1,
    );

    // Reset and update quiz state with new JSON
    _ref.read(quizStateProvider.notifier).resetQuiz();
    await _ref.read(quizStateProvider.notifier).updateQuizJson(story.quizJson);
  }

  /// Saves a new custom story and stores it in SharedPreferences.
  Future<void> updateStory(String newStoryText) async {
    if (newStoryText.trim().isEmpty) return;
    
    // Stop any narration
    await stopReading();
    
    // Save to cache
    await _ref.read(storageServiceProvider).saveStoryText(newStoryText);
    
    // Update local state
    state = state.copyWith(
      storyText: newStoryText,
      audioState: AudioState.idle,
    );
  }
}

/// A provider that exposes the StoryNotifier.
final storyStateProvider = StateNotifierProvider<StoryNotifier, StoryState>((ref) {
  return StoryNotifier(ref);
});

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  // Callbacks for notifying listeners
  VoidCallback? onStart;
  VoidCallback? onComplete;
  void Function(String message)? onError;
  void Function(String text, int start, int end, String word)? onProgress;

  TtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      // Configure for kid-friendly voice
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.45); // Slower and easier to follow
      await _flutterTts.setPitch(1.1);       // Slightly higher pitch for a friendly/cute robot voice
      await _flutterTts.setVolume(1.0);

      _flutterTts.setStartHandler(() {
        if (onStart != null) onStart!();
      });

      _flutterTts.setCompletionHandler(() {
        if (onComplete != null) onComplete!();
      });

      _flutterTts.setErrorHandler((msg) {
        if (onError != null) onError!(msg.toString());
      });

      _flutterTts.setProgressHandler((String text, int start, int end, String word) {
        if (onProgress != null) onProgress!(text, start, end, word);
      });
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
    }
  }

  /// Speaks the given text.
  Future<void> speak(String text) async {
    try {
      if (text.isEmpty) return;
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint('TTS speak failed: $e');
      if (onError != null) {
        onError!('Pip couldn\'t read the story right now.');
      }
    }
  }

  /// Stops any ongoing text-to-speech narration.
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint('TTS stop failed: $e');
    }
  }
}

/// A Riverpod provider for the TtsService.
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  // Clean up TTS resource when provider is disposed
  ref.onDispose(() {
    service.stop();
  });
  return service;
});

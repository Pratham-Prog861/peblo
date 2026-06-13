import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_strings.dart';
import '../features/story/story_state.dart';

class StoryCard extends ConsumerWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyState = ref.watch(storyStateProvider);
    final text = storyState.storyText;
    final start = storyState.wordStart;
    final end = storyState.wordEnd;

    // Determine the style elements
    const double fontSize = 20.0;
    const double lineHeight = 1.6;
    const TextStyle normalStyle = TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: AppColors.textDark,
      fontWeight: FontWeight.w500,
      fontFamily: 'Outfit', // Uses Outfit or fallback Sans-Serif
    );

    final TextStyle highlightStyle = TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: AppColors.primaryPurple,
      backgroundColor: AppColors.brightYellow.withOpacity(0.4),
      fontWeight: FontWeight.bold,
      fontFamily: 'Outfit',
    );

    // Dynamic word highlighting calculation
    InlineSpan textSpan;
    if (start >= 0 && end > start && end <= text.length) {
      final String before = text.substring(0, start);
      final String word = text.substring(start, end);
      final String after = text.substring(end);

      textSpan = TextSpan(
        children: [
          TextSpan(text: before, style: normalStyle),
          TextSpan(text: word, style: highlightStyle),
          TextSpan(text: after, style: normalStyle),
        ],
      );
    } else {
      textSpan = TextSpan(text: text, style: normalStyle);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
        border: Border.all(
          color: AppColors.primaryPurple.withOpacity(0.08),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_stories,
                  color: AppColors.primaryPink,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Story Time',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryPink,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: textSpan,
          ),
        ],
      ),
    );
  }
}

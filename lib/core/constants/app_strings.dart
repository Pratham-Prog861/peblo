import 'package:flutter/material.dart';

class StoryConfig {
  final String title;
  final String text;
  final String quizJson;
  final String icon; // Emoji icon for kids

  const StoryConfig({
    required this.title,
    required this.text,
    required this.quizJson,
    required this.icon,
  });
}

class AppStrings {
  static const String appName = 'AI Story Buddy & Quiz';

  // Storage Keys
  static const String keyStoryText = 'cached_story_text';
  static const String keyQuizJson = 'cached_quiz_json';
  static const String keySelectedStoryIndex = 'selected_story_index';

  // Lottie Animation Network URLs
  static const String buddyIdleUrl =
      'https://assets7.lottiefiles.com/packages/lf20_myejupn5.json'; 
  static const String buddyReadingUrl =
      'https://assets7.lottiefiles.com/packages/lf20_cxdpwyqy.json'; 
  static const String buddyThinkingUrl =
      'https://assets7.lottiefiles.com/packages/lf20_uzvwclps.json'; 
  static const String buddyHappyUrl =
      'https://assets7.lottiefiles.com/packages/lf20_obh5cwy8.json'; 
  static const String buddySadUrl =
      'https://assets7.lottiefiles.com/packages/lf20_to19kx8y.json';

  // Collection of longer, realistic, and highly engaging stories for kids
  static const List<StoryConfig> stories = [
    StoryConfig(
      title: 'Pip\'s Blue Gear',
      icon: '🤖',
      text: 'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods. He checked under the giant purple mushrooms and behind the green mossy rocks, but it was nowhere to be found. Soon, a friendly squirrel named Samy climbed down a tall oak tree. Samy saw the blue gear shining high up in a magpie\'s nest and helped Pip retrieve it by throwing a pinecone to startle the bird. Pip was so happy to have his gear back!',
      quizJson: '''{
        "question": "What colour was Pip the Robot's lost gear?",
        "options": ["Red", "Green", "Blue", "Yellow"],
        "answer": "Blue"
      }''',
    ),
    StoryConfig(
      title: 'Sparky\'s Falling Star',
      icon: '⭐',
      text: 'Deep in the night sky, a baby star named Sparky slipped from the Milky Way and landed softly in a bubble-gum pond on Earth. Sparky was scared because his light was starting to fade. A wise old frog named Barnaby hopped over and suggested Sparky tickle the pond lily to create giant soap bubbles. The bubbles floated Sparky high back into the sky, where he reclaimed his home. Sparky glowed brighter than ever before!',
      quizJson: '''{
        "question": "Where did Sparky the Star land when he fell?",
        "options": ["On a grassy hill", "In a bubble-gum pond", "On a sandy beach"],
        "answer": "In a bubble-gum pond"
      }''',
    ),
    StoryConfig(
      title: 'Bella\'s Magic Brush',
      icon: '🐰',
      text: 'Bella the bunny found a golden paint brush near a rainbow stream. To her surprise, whatever she painted became real! She painted a delicious giant carrot, and pop, it appeared right in front of her. But then, a sad little bird flew down, having lost its nest in a stormy wind. Bella smiled, dipped her brush in sky-blue paint, and painted a cozy wooden birdhouse. The bird happily chirped, flew inside, and made it its new home.',
      quizJson: '''{
        "question": "What did Bella the bunny paint for the sad bird?",
        "options": ["A basket of carrots", "A cozy wooden birdhouse", "A golden key", "A warm wool blanket", "A shiny new wing"],
        "answer": "A cozy wooden birdhouse"
      }''',
    ),
  ];
}

class AppColors {
  // Vibrant Peblo-inspired palette for children
  static const Color primaryPurple = Color(0xFF6C5CE7); // Playful Violet
  static const Color primaryPink = Color(0xFFFF7675);   // Coral Pink
  static const Color accentTeal = Color(0xFF00CEC9);    // Happy Teal
  static const Color brightYellow = Color(0xFFFFD200);   // Warm Yellow
  static const Color softBlue = Color(0xFF74B9FF);      // Cloud Blue
  
  static const Color backgroundLight = Color(0xFFF7F9FC); // Creamy white
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF2D3436);
  static const Color textLight = Color(0xFF636E72);
  static const Color correctGreen = Color(0xFF2ECC71);
  static const Color wrongRed = Color(0xFFE74C3C);
}

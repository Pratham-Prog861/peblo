import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:peblo/core/models/story_quiz_model.dart';

void main() {
  group('QuizModel Deserialization Tests', () {
    test('Should parse default 4-option quiz correctly', () {
      const jsonStr = '''{
        "question": "What colour was Pip the Robot's lost gear?",
        "options": ["Red", "Green", "Blue", "Yellow"],
        "answer": "Blue"
      }''';

      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final quiz = QuizModel.fromJson(jsonMap);

      expect(quiz.question, equals("What colour was Pip the Robot's lost gear?"));
      expect(quiz.options, equals(["Red", "Green", "Blue", "Yellow"]));
      expect(quiz.answer, equals("Blue"));
    });

    test('Should parse 3-option quiz correctly (dynamic support)', () {
      const jsonStr = '''{
        "question": "Where did Pip lose his gear?",
        "options": ["Whispering Woods", "Sparkling Sea", "Sunny Desert"],
        "answer": "Whispering Woods"
      }''';

      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final quiz = QuizModel.fromJson(jsonMap);

      expect(quiz.options.length, equals(3));
      expect(quiz.options[0], equals("Whispering Woods"));
      expect(quiz.answer, equals("Whispering Woods"));
    });

    test('Should parse 5-option quiz correctly (dynamic support)', () {
      const jsonStr = '''{
        "question": "Who helped Pip find his gear?",
        "options": ["Bella Bear", "Samy Squirrel", "Daisy Deer", "Danny Duck", "You"],
        "answer": "You"
      }''';

      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final quiz = QuizModel.fromJson(jsonMap);

      expect(quiz.options.length, equals(5));
      expect(quiz.options[4], equals("You"));
      expect(quiz.answer, equals("You"));
    });

    test('Should handle null/missing values gracefully', () {
      const jsonStr = '{}';
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final quiz = QuizModel.fromJson(jsonMap);

      expect(quiz.question, equals(''));
      expect(quiz.options, isEmpty);
      expect(quiz.answer, equals(''));
    });
  });

  group('StoryModel Deserialization Tests', () {
    test('Should parse story correctly', () {
      const jsonStr = '''{
        "title": "Pip's Adventure",
        "text": "Pip lost his gear..."
      }''';

      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      final story = StoryModel.fromJson(jsonMap);

      expect(story.title, equals("Pip's Adventure"));
      expect(story.text, equals("Pip lost his gear..."));
    });
  });
}

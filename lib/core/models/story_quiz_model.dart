class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  /// Factory constructor to parse the JSON data.
  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      question: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      answer: json['answer'] as String? ?? '',
    );
  }

  /// Converts the QuizModel instance back to a JSON Map.
  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'answer': answer,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizModel &&
          runtimeType == other.runtimeType &&
          question == other.question &&
          options.toString() == other.options.toString() &&
          answer == other.answer;

  @override
  int get hashCode => question.hashCode ^ options.hashCode ^ answer.hashCode;
}

class StoryModel {
  final String text;
  final String title;

  const StoryModel({
    required this.text,
    required this.title,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      text: json['text'] as String? ?? '',
      title: json['title'] as String? ?? 'Pip\'s Adventure',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'title': title,
    };
  }
}

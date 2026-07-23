class QuizModel {
  final String question;
  final String correctAnswer;
  final List<String> options;

  QuizModel({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    List<String> allOptions = List<String>.from(json['incorrect_answers']);
    allOptions.add(json['correct_answer']);
    allOptions.shuffle(); // Mengacak urutan pilihan jawaban

    return QuizModel(
      question: _decodeHtml(json['question']),
      correctAnswer: _decodeHtml(json['correct_answer']),
      options: allOptions.map((e) => _decodeHtml(e)).toList(),
    );
  }

  static String _decodeHtml(String input) {
    return input
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
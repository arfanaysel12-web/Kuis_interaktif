import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz_model.dart';
import 'storage_service.dart';

class AuthProvider with ChangeNotifier {
  final List<UserModel> _defaultUsers = [
    UserModel(
      name: 'Aysel',
      email: 'aysel@gmail.smkjp1',
      password: '123',
      highScore: 280,
      history: [
        QuizHistoryModel(
          categoryName: 'Sejarah & Kebudayaan',
          score: 280,
          grade: 'A+',
          date: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    UserModel(name: 'Budi Santoso', email: 'budi@gmail.com', password: '123', highScore: 240),
    UserModel(name: 'Siti Rahma', email: 'siti@gmail.com', password: '123', highScore: 200),
  ];

  List<UserModel> _users = [];
  UserModel? _currentUser;
  bool _isLoaded = false;

  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;
  bool get isLoaded => _isLoaded;
  List<UserModel> get users => _users;

  List<UserModel> get leaderboard {
    List<UserModel> sortedList = List.from(_users);
    sortedList.sort((a, b) => b.highScore.compareTo(a.highScore));
    return sortedList;
  }

  Future<void> init() async {
    final savedUsers = await StorageService.loadUsers();
    if (savedUsers.isEmpty) {
      _users = List.from(_defaultUsers);
      await StorageService.saveUsers(_users);
    } else {
      _users = savedUsers;
    }

    final savedEmail = await StorageService.loadCurrentUserEmail();
    if (savedEmail != null) {
      try {
        _currentUser = _users.firstWhere(
          (u) => u.email.trim().toLowerCase() == savedEmail.trim().toLowerCase(),
        );
      } catch (_) {
        _currentUser = null;
      }
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<String?> register(String name, String email, String password) async {
    String cleanEmail = email.trim().toLowerCase();
    String cleanPass = password.trim();

    bool emailExists = _users.any((u) => u.email.trim().toLowerCase() == cleanEmail);
    if (emailExists) return 'Email sudah terdaftar!';

    UserModel newUser = UserModel(name: name.trim(), email: cleanEmail, password: cleanPass);
    _users.add(newUser);
    _currentUser = newUser;
    await _save();
    return null;
  }

  Future<String?> login(String email, String password) async {
    String cleanEmail = email.trim().toLowerCase();
    String cleanPass = password.trim();

    try {
      UserModel user = _users.firstWhere(
        (u) => u.email.trim().toLowerCase() == cleanEmail && u.password.trim() == cleanPass,
      );
      _currentUser = user;
      await _save();
      return null;
    } catch (e) {
      return 'Email atau Password salah! Pastikan ketik dengan benar.';
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await StorageService.saveCurrentUserEmail(null);
    notifyListeners();
  }

  Future<void> addQuizHistory(String categoryName, int score, String grade, int correctAnswers) async {
    if (_currentUser != null) {
      _currentUser!.history.insert(
        0,
        QuizHistoryModel(
          categoryName: categoryName,
          score: score,
          correctAnswers: correctAnswers,
          grade: grade,
          date: DateTime.now(),
        ),
      );

      if (score > _currentUser!.highScore) {
        _currentUser!.highScore = score;
      }
      await _save();
    }
  }

  Future<void> _save() async {
    await StorageService.saveUsers(_users);
    await StorageService.saveCurrentUserEmail(_currentUser?.email);
    notifyListeners();
  }
}

class QuizProvider with ChangeNotifier {
  List<QuizModel> _questions = [];
  List<UserAnswerModel> _userAnswers = [];
  int _currentIndex = 0;
  int _score = 0;
  int _timeBonus = 0;
  bool _quizStarted = false;
  int _selectedCategory = 0;
  String _currentCategoryName = '';

  int _timerDuration = 15;
  int _currentAnswerTime = 0;

  int _currentStreak = 0;
  int _bestStreak = 0;

  int _totalQuizzesPlayed = 0;
  int _bestScoreAllTime = 0;

  Map<int, Map<String, dynamic>> _customCategories = {};

  List<QuizModel> get questions => _questions;
  List<UserAnswerModel> get userAnswers => _userAnswers;
  int get currentIndex => _currentIndex;
  int get score => _score;
  int get timeBonus => _timeBonus;
  bool get quizStarted => _quizStarted;
  String get currentCategoryName => _currentCategoryName;
  bool get finished => _quizStarted && _currentIndex >= _questions.length;

  int get timerDuration => _timerDuration;
  int get currentAnswerTime => _currentAnswerTime;

  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  int get totalCorrect => _userAnswers.where((a) => a.isCorrect).length;
  int get totalWrong => _userAnswers.where((a) => !a.isCorrect).length;
  int get totalQuizzesPlayed => _totalQuizzesPlayed;
  int get bestScoreAllTime => _bestScoreAllTime;

  int get correctCount => _userAnswers.where((a) => a.isCorrect).length;
  int get wrongCount => _userAnswers.where((a) => !a.isCorrect).length;

  String get grade {
    if (_score >= 260) return 'A+';
    if (_score >= 200) return 'B';
    if (_score >= 140) return 'C';
    return 'D';
  }

  Map<int, Map<String, dynamic>> get allCategories {
    final base = LocalQuizData.getCategoryData();
    base.addAll(_customCategories);
    return base;
  }

  Map<int, Map<String, dynamic>> get customCategories => _customCategories;

  Future<void> init() async {
    _timerDuration = await StorageService.loadTimerDuration();
    final stats = await StorageService.loadQuizStats();
    _totalQuizzesPlayed = stats['total'] ?? 0;
    _bestScoreAllTime = stats['best'] ?? 0;
    final custom = await StorageService.loadCustomQuestions();
    if (custom != null) {
      _customCategories = custom;
    }
    notifyListeners();
  }

  Future<void> setTimerDuration(int seconds) async {
    _timerDuration = seconds;
    await StorageService.saveTimerDuration(seconds);
    notifyListeners();
  }

  void startQuiz(int categoryId) {
    _selectedCategory = categoryId;
    _quizStarted = true;
    _score = 0;
    _timeBonus = 0;
    _currentIndex = 0;
    _userAnswers = [];
    _currentStreak = 0;

    final allData = allCategories;
    final categoryData = allData[categoryId];
    _currentCategoryName = categoryData?['name'] ?? 'Kuis General';

    List<QuizModel> rawQuestions = List.from(categoryData?['questions'] ?? []);
    rawQuestions.shuffle();
    _questions = rawQuestions;

    for (var q in _questions) {
      q.options.shuffle();
    }

    notifyListeners();
  }

  void answer(String selectedAnswer, BuildContext context, {int elapsedSeconds = 0}) {
    if (finished || _questions.isEmpty) return;

    QuizModel currentQ = _questions[_currentIndex];
    bool isCorrect = selectedAnswer == currentQ.correctAnswer;

    if (isCorrect) {
      _score += 20;
      _currentStreak++;
      if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;

      int bonus = 0;
      if (elapsedSeconds <= 3) {
        bonus = 10;
      } else if (elapsedSeconds <= 7) {
        bonus = 5;
      } else if (elapsedSeconds <= 12) {
        bonus = 2;
      }
      _timeBonus += bonus;
      _score += bonus;
    } else {
      _currentStreak = 0;
    }

    _userAnswers.add(UserAnswerModel(
      question: currentQ,
      selectedAnswer: selectedAnswer,
      isCorrect: isCorrect,
    ));

    if (_currentIndex == _questions.length - 1) {
      Provider.of<AuthProvider>(context, listen: false)
          .addQuizHistory(_currentCategoryName, _score, grade, correctCount);
      _totalQuizzesPlayed++;
      if (_score > _bestScoreAllTime) _bestScoreAllTime = _score;
      StorageService.saveQuizStats(_totalQuizzesPlayed, _bestScoreAllTime);
    }

    nextQuestion();
  }

  void recordAnswer(String selectedAnswer, bool isCorrect) {
    // Legacy method - no longer needed
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void backToCategories() {
    _quizStarted = false;
    notifyListeners();
  }

  void restart() {
    startQuiz(_selectedCategory);
  }

  void setCurrentAnswerTime(int seconds) {
    _currentAnswerTime = seconds;
  }

  // CRUD Custom Categories & Questions
  Future<void> addCategory(String name, String desc, IconData icon, Color color) async {
    int newId = 1;
    final existingIds = allCategories.keys.toList();
    while (existingIds.contains(newId)) {
      newId++;
    }

    _customCategories[newId] = {
      'name': name,
      'desc': desc,
      'icon': icon,
      'color': color,
      'questions': <QuizModel>[],
    };

    await StorageService.saveCustomQuestions(_customCategories);
    notifyListeners();
  }

  Future<void> updateCategory(int id, String name, String desc) async {
    if (_customCategories.containsKey(id)) {
      _customCategories[id]!['name'] = name;
      _customCategories[id]!['desc'] = desc;
      await StorageService.saveCustomQuestions(_customCategories);
      notifyListeners();
    }
  }

  Future<void> deleteCategory(int id) async {
    _customCategories.remove(id);
    await StorageService.saveCustomQuestions(_customCategories);
    notifyListeners();
  }

  Future<void> addQuestion(int categoryId, String question, String correctAnswer, List<String> options) async {
    if (_customCategories.containsKey(categoryId)) {
      final questions = _customCategories[categoryId]!['questions'] as List<QuizModel>;
      questions.add(QuizModel(
        question: question,
        correctAnswer: correctAnswer,
        options: options,
      ));
      await StorageService.saveCustomQuestions(_customCategories);
      notifyListeners();
    }
  }

  Future<void> updateQuestion(int categoryId, int questionIndex, String question, String correctAnswer, List<String> options) async {
    if (_customCategories.containsKey(categoryId)) {
      final questions = _customCategories[categoryId]!['questions'] as List<QuizModel>;
      if (questionIndex >= 0 && questionIndex < questions.length) {
        questions[questionIndex] = QuizModel(
          question: question,
          correctAnswer: correctAnswer,
          options: options,
        );
        await StorageService.saveCustomQuestions(_customCategories);
        notifyListeners();
      }
    }
  }

  Future<void> deleteQuestion(int categoryId, int questionIndex) async {
    if (_customCategories.containsKey(categoryId)) {
      final questions = _customCategories[categoryId]!['questions'] as List<QuizModel>;
      if (questionIndex >= 0 && questionIndex < questions.length) {
        questions.removeAt(questionIndex);
        await StorageService.saveCustomQuestions(_customCategories);
        notifyListeners();
      }
    }
  }
}

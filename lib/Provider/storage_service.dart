import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz_model.dart';

class StorageService {
  static const String _keyUsers = 'users_data';
  static const String _keyCurrentUser = 'current_user_email';
  static const String _keyCustomQuestions = 'custom_questions';
  static const String _keyTimerDuration = 'timer_duration';
  static const String _keyTotalQuizzes = 'total_quizzes';
  static const String _keyBestScore = 'best_score';

  static Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final list = users.map((u) => jsonEncode({
      'name': u.name,
      'email': u.email,
      'password': u.password,
      'highScore': u.highScore,
        'history': u.history.map((h) => {
        'categoryName': h.categoryName,
        'score': h.score,
        'correctAnswers': h.correctAnswers,
        'grade': h.grade,
        'date': h.date.toIso8601String(),
      }).toList(),
    })).toList();
    await prefs.setStringList(_keyUsers, list);
  }

  static Future<List<UserModel>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyUsers);
    if (list == null) return [];

    return list.map((s) {
      final map = jsonDecode(s);
      return UserModel(
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        password: map['password'] ?? '',
        highScore: map['highScore'] ?? 0,
        history: (map['history'] as List? ?? []).map((h) => QuizHistoryModel(
          categoryName: h['categoryName'] ?? '',
          score: h['score'] ?? 0,
          correctAnswers: h['correctAnswers'] ?? 0,
          grade: h['grade'] ?? '',
          date: DateTime.parse(h['date']),
        )).toList(),
      );
    }).toList();
  }

  static Future<void> saveCurrentUserEmail(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null) {
      await prefs.remove(_keyCurrentUser);
    } else {
      await prefs.setString(_keyCurrentUser, email);
    }
  }

  static Future<String?> loadCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUser);
  }

  static Future<void> saveCustomQuestions(Map<int, Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    final serialized = <String, dynamic>{};
    data.forEach((key, value) {
      final questions = (value['questions'] as List<QuizModel>).map((q) => {
        'question': q.question,
        'correctAnswer': q.correctAnswer,
        'options': q.options,
      }).toList();
      serialized[key.toString()] = {
        'name': value['name'],
        'desc': value['desc'],
        'questions': questions,
      };
    });
    await prefs.setString(_keyCustomQuestions, jsonEncode(serialized));
  }

  static Future<Map<int, Map<String, dynamic>>?> loadCustomQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_keyCustomQuestions);
    if (str == null) return null;

    final decoded = jsonDecode(str) as Map<String, dynamic>;
    final result = <int, Map<String, dynamic>>{};

    decoded.forEach((key, value) {
      final questions = (value['questions'] as List).map((q) => QuizModel(
        question: q['question'] ?? '',
        correctAnswer: q['correctAnswer'] ?? '',
        options: List<String>.from(q['options'] ?? []),
      )).toList();

      result[int.parse(key)] = {
        'name': value['name'] ?? '',
        'desc': value['desc'] ?? '',
        'icon': Icons.quiz_rounded,
        'color': Colors.teal,
        'questions': questions,
      };
    });

    return result;
  }

  static Future<void> saveTimerDuration(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTimerDuration, seconds);
  }

  static Future<int> loadTimerDuration() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTimerDuration) ?? 15;
  }

  static Future<void> saveQuizStats(int total, int best) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTotalQuizzes, total);
    await prefs.setInt(_keyBestScore, best);
  }

  static Future<Map<String, int>> loadQuizStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'total': prefs.getInt(_keyTotalQuizzes) ?? 0,
      'best': prefs.getInt(_keyBestScore) ?? 0,
    };
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ProgressStore {
  static const _completedKey = 'video_lessons.completed';
  static const _scoresKey = 'video_lessons.quiz_scores';

  /// Ids of lessons whose video was watched to the end.
  static Future<Set<String>> loadCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_completedKey) ?? <String>[]).toSet();
  }

  static Future<void> markCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    final done = (prefs.getStringList(_completedKey) ?? <String>[]).toSet()
      ..add(lessonId);
    await prefs.setStringList(_completedKey, done.toList());
  }

  /// Best score per quiz, for example {quiz_1: {score: 5, total: 7}}.
  static Future<Map<String, dynamic>> loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scoresKey);
    return raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> saveScore(String quizId, int score, int total) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = await loadScores();
    final old = scores[quizId] as Map<String, dynamic>?;
    if (old == null || (old['score'] as int) < score) {
      scores[quizId] = {'score': score, 'total': total};
      await prefs.setString(_scoresKey, jsonEncode(scores));
    }
  }
}
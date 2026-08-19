import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  final SharedPreferences _prefs;

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._read();
    state._touchStreak();
    return state;
  }

  ThemeMode themeMode = ThemeMode.dark;
  int xp = 0;
  int streak = 1;
  String lastActiveDay = '';
  final Map<String, String> lessonStatus = {};
  final Map<String, int> quizScores = {};
  final Set<String> awardedEvents = {};

  void _read() {
    final theme = _prefs.getString('theme_mode') ?? 'dark';
    themeMode = theme == 'light' ? ThemeMode.light : ThemeMode.dark;
    xp = _prefs.getInt('xp') ?? 0;
    streak = _prefs.getInt('streak') ?? 1;
    lastActiveDay = _prefs.getString('last_active_day') ?? '';
    lessonStatus.addAll(_decodeStringMap(_prefs.getString('lesson_status')));
    quizScores.addAll(_decodeIntMap(_prefs.getString('quiz_scores')));
    awardedEvents.addAll(_prefs.getStringList('awarded_events') ?? const []);
  }

  void _touchStreak() {
    final now = DateTime.now();
    final today = _dateKey(now);
    if (lastActiveDay.isEmpty) {
      lastActiveDay = today;
      streak = 1;
      _persist();
      return;
    }
    if (lastActiveDay == today) return;
    final previous = DateTime.tryParse(lastActiveDay);
    if (previous != null) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(DateTime(previous.year, previous.month, previous.day))
          .inDays;
      streak = diff == 1 ? streak + 1 : 1;
    } else {
      streak = 1;
    }
    lastActiveDay = today;
    _persist();
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _persist();
    notifyListeners();
  }

  String statusFor(String courseId, String lessonId) =>
      lessonStatus['$courseId:$lessonId'] ?? 'not_started';

  void startLesson(String courseId, String lessonId) {
    final key = '$courseId:$lessonId';
    if ((lessonStatus[key] ?? 'not_started') == 'not_started') {
      lessonStatus[key] = 'in_progress';
      awardXp(10, 'start:$key');
    } else {
      notifyListeners();
    }
    _persist();
  }

  void completeLesson(String courseId, String lessonId) {
    final key = '$courseId:$lessonId';
    lessonStatus[key] = 'completed';
    awardXp(80, 'complete:$key');
    _persist();
  }

  int completedFor(String courseId) => lessonStatus.entries
      .where((entry) => entry.key.startsWith('$courseId:') && entry.value == 'completed')
      .length;

  void awardXp(int amount, String eventId) {
    if (!awardedEvents.add(eventId)) return;
    xp += amount;
    _persist();
    notifyListeners();
  }

  void saveQuizScore(String courseId, String moduleId, int score) {
    final key = '$courseId:$moduleId';
    final previous = quizScores[key] ?? -1;
    if (score > previous) quizScores[key] = score;
    awardXp(score >= 70 ? 100 : 35, 'quiz:$key:${score >= 70 ? 'pass' : 'attempt'}');
    _persist();
  }

  int? quizScoreFor(String courseId, String moduleId) => quizScores['$courseId:$moduleId'];

  void resetAllProgress() {
    xp = 0;
    streak = 1;
    lessonStatus.clear();
    quizScores.clear();
    awardedEvents.clear();
    lastActiveDay = _dateKey(DateTime.now());
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs.setString('theme_mode', themeMode == ThemeMode.light ? 'light' : 'dark');
    await _prefs.setInt('xp', xp);
    await _prefs.setInt('streak', streak);
    await _prefs.setString('last_active_day', lastActiveDay);
    await _prefs.setString('lesson_status', jsonEncode(lessonStatus));
    await _prefs.setString('quiz_scores', jsonEncode(quizScores));
    await _prefs.setStringList('awarded_events', awardedEvents.toList());
  }

  static Map<String, String> _decodeStringMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return map.map((key, value) => MapEntry(key, value.toString()));
    } catch (_) {
      return {};
    }
  }

  static Map<String, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return map.map((key, value) => MapEntry(key, (value as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  static String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

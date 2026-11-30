import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../srs/fsrs.dart';

/// Persists FSRS memory state, streak and XP.
///
/// Uses shared_preferences so the scaffold works today with zero codegen.
/// Phase 2 (@mozhi-flashcard-engine) migrates this to Isar (+ review logs)
/// behind the same API.
class ProgressStore {
  ProgressStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kStates = 'mozhi.states.v1';
  static const _kXp = 'mozhi.xp';
  static const _kStreak = 'mozhi.streak';
  static const _kLastDay = 'mozhi.lastDay';
  static const _kTodayCount = 'mozhi.todayCount';
  static const _kSpoken = 'mozhi.spoken';

  Map<String, MemoryState> loadStates() {
    final raw = _prefs.getString(_kStates);
    if (raw == null) return {};
    final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
    return map.map((k, v) => MapEntry(k, MemoryState.fromJson((v as Map).cast<String, dynamic>())));
  }

  Future<void> saveStates(Map<String, MemoryState> states) =>
      _prefs.setString(_kStates, jsonEncode(states.map((k, v) => MapEntry(k, v.toJson()))));

  int get xp => _prefs.getInt(_kXp) ?? 0;
  int get streak => _prefs.getInt(_kStreak) ?? 0;
  int get spokenCount => _prefs.getInt(_kSpoken) ?? 0;

  /// Cards completed today (resets on a new day).
  int todayCount(DateTime now) => _prefs.getString(_kLastDay) == _day(now) ? (_prefs.getInt(_kTodayCount) ?? 0) : 0;

  /// Record one completed item; maintains the streak by calendar day.
  Future<void> recordActivity(DateTime now, {int xpGained = 10}) async {
    final today = _day(now);
    final last = _prefs.getString(_kLastDay);
    if (last != today) {
      final yesterday = _day(now.subtract(const Duration(days: 1)));
      await _prefs.setInt(_kStreak, last == yesterday ? streak + 1 : 1);
      await _prefs.setString(_kLastDay, today);
      await _prefs.setInt(_kTodayCount, 0);
    }
    await _prefs.setInt(_kTodayCount, (_prefs.getInt(_kTodayCount) ?? 0) + 1);
    await _prefs.setInt(_kXp, xp + xpGained);
  }

  Future<void> recordSpoken() => _prefs.setInt(_kSpoken, spokenCount + 1);

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';
}

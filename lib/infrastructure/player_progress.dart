import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/domain/snake_engine.dart';

class PlayerProgress {
  PlayerProgress._();
  static final instance = PlayerProgress._();
  int runs = 0, food = 0, longest = 3, theme = 0;
  double seconds = 0;
  List<String> recent = [];
  Future<void> _writes = Future.value();
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('snek.progress.v1');
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      runs = data['runs'] as int;
      food = data['food'] as int;
      longest = data['longest'] as int;
      seconds = (data['seconds'] as num).toDouble();
      theme = (data['theme'] as int) % 3;
      recent = (data['recent'] as List).cast<String>().take(5).toList();
    } catch (_) {
      /* A corrupt/unavailable store must not block play. */
    }
  }

  void record(SnakeEngine engine, {bool abandoned = false}) {
    if (engine.tick == 0 && engine.elapsedSeconds == 0) return;
    runs++;
    food += engine.score ~/ 10;
    seconds += engine.elapsedSeconds;
    if (engine.body.length > longest) longest = engine.body.length;
    recent.insert(
      0,
      '${engine.mode.label} / ${engine.score} / ${abandoned
          ? "QUIT"
          : engine.status == RunStatus.won
          ? "DONE"
          : "LOST"}',
    );
    recent = recent.take(5).toList();
    save();
  }

  void cycleTheme() {
    theme = (theme + 1) % 3;
    save();
  }

  void save() {
    final snapshot = jsonEncode({
      'runs': runs,
      'food': food,
      'longest': longest,
      'seconds': seconds,
      'theme': theme,
      'recent': recent,
    });
    _writes = _writes.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('snek.progress.v1', snapshot);
      } catch (_) {}
    });
  }

  Future<void> get flushed => _writes;
}

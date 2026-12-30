import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Cue { tap, navigate, turn, eat, start, pause, collision, victory }

/// Pooled, best-effort audio and throttled haptics, adapted from Flutris.
class FeedbackService {
  FeedbackService._();
  static final instance = FeedbackService._();
  bool sound = true, music = true, haptics = true;
  bool suspended = false;
  bool _ready = false;
  String? _wanted, _current;
  final Map<Cue, AudioPool> _pools = {};
  final Map<Cue, DateTime> _last = {};
  Future<void> _musicQueue = Future.value();
  void Function(Cue)? onCue;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      sound = prefs.getBool('snek.sound') ?? true;
      music = prefs.getBool('snek.music') ?? true;
      haptics = prefs.getBool('snek.haptics') ?? true;
    } catch (_) {}
    for (final cue in Cue.values) {
      try {
        _pools[cue] = await FlameAudio.createPool(
          '${cue.name}.wav',
          minPlayers: 1,
          maxPlayers: 3,
        );
      } catch (_) {}
    }
    _ready = true;
    _syncMusic();
  }

  void play(Cue cue) {
    if (suspended) return;
    final now = DateTime.now();
    if (now.difference(_last[cue] ?? DateTime(1970)).inMilliseconds < 65) {
      return;
    }
    _last[cue] = now;
    onCue?.call(cue);
    if (haptics) {
      _guard(
        () => switch (cue) {
          Cue.eat || Cue.start => HapticFeedback.mediumImpact(),
          Cue.collision => HapticFeedback.heavyImpact(),
          Cue.victory => HapticFeedback.successNotification(),
          Cue.turn || Cue.navigate => HapticFeedback.lightImpact(),
          _ => HapticFeedback.selectionClick(),
        },
      );
    }
    final pool = _pools[cue];
    if (sound && pool != null) {
      _guard(() async {
        await pool.start(volume: cue == Cue.turn ? .22 : .55);
      });
    }
  }

  void setTrack(String? track) {
    _wanted = track;
    _syncMusic();
  }

  void suspend(bool value) {
    suspended = value;
    _syncMusic();
  }

  void toggle(String key) {
    switch (key) {
      case 'sound':
        sound = !sound;
      case 'music':
        music = !music;
      case 'haptics':
        haptics = !haptics;
    }
    _guard(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('snek.$key', switch (key) {
        'sound' => sound,
        'music' => music,
        _ => haptics,
      });
    });
    _syncMusic();
    play(Cue.tap);
  }

  void _syncMusic() {
    _musicQueue = _musicQueue.then((_) async {
      if (!_ready) return;
      final target = music && !suspended ? _wanted : null;
      if (target == _current) return;
      try {
        await FlameAudio.bgm.stop();
        _current = null;
        if (target != null) {
          await FlameAudio.bgm.initialize();
          await FlameAudio.bgm.play('$target.wav', volume: .24);
          _current = target;
        }
      } catch (_) {
        _current = null;
      }
    });
  }

  void _guard(Future<void> Function() action) {
    try {
      unawaited(action().catchError((Object _) {}));
    } catch (_) {}
  }
}

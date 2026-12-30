import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snek/game/domain/snake_engine.dart';
import 'package:snek/infrastructure/player_progress.dart';
import 'package:snek/main.dart';

void main() {
  test(
    'Time Attack counts simulation time, pauses and ends at sixty seconds',
    () {
      final e = SnakeEngine(width: 6, height: 6, mode: GameMode.timeAttack)
        ..start();
      e.food = const Point(0, 0);
      for (var i = 0; i < 20; i++) {
        e.step();
      }
      e.pause();
      final before = e.elapsedSeconds;
      for (var i = 0; i < 50; i++) {
        e.step();
      }
      expect(e.elapsedSeconds, before);
      e.resume();
      for (var i = 0; i < 400 && e.status == RunStatus.playing; i++) {
        e.step();
      }
      expect(e.status, RunStatus.won);
      expect(e.elapsedSeconds, 60);
      expect(e.remainingSeconds, 0);
    },
  );
  test('Zen wraps at a fixed slow pace after collecting food', () {
    final e = SnakeEngine(width: 6, height: 6, mode: GameMode.zen)..start();
    final speed = e.tickSeconds;
    e.food = Point(e.body.first.x + 1, e.body.first.y);
    e.step();
    expect(e.score, 10);
    expect(e.tickSeconds, speed);
    e.food = const Point(0, 0);
    e.step();
    e.step();
    expect(e.body.first.x, 0);
    expect(e.status, RunStatus.playing);
  });
  test(
    'Maze obstacles exclude food and starting body and cause collisions',
    () {
      final e = SnakeEngine(mode: GameMode.maze)..start();
      expect(e.obstacles, isNotEmpty);
      expect(e.obstacles.intersection(e.body.toSet()), isEmpty);
      expect(e.obstacles.contains(e.food), false);
      e.food = const Point(0, 0);
      for (var i = 0; i < 5; i++) {
        e.step();
      }
      e.turn(Direction.up);
      for (var i = 0; i < 3; i++) {
        e.step();
      }
      expect(e.status, RunStatus.lost);
      // Flood-fill proves all free cells of the shipped layout are reachable.
      final seen = {e.body.first};
      final queue = [e.body.first];
      while (queue.isNotEmpty) {
        final p = queue.removeLast();
        for (final d in Direction.values) {
          final next = Point(p.x + d.dx, p.y + d.dy);
          if (next.x >= 0 &&
              next.y >= 0 &&
              next.x < e.width &&
              next.y < e.height &&
              !e.obstacles.contains(next) &&
              seen.add(next)) {
            queue.add(next);
          }
        }
      }
      expect(seen.length, e.width * e.height - e.obstacles.length);
    },
  );
  test('run statistics, history and arena theme survive reload', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = PlayerProgress.instance;
    final e = SnakeEngine()..start();
    e.food = Point(e.body.first.x + 1, e.body.first.y);
    e.step();
    progress.record(e, abandoned: true);
    progress.cycleTheme();
    await progress.flushed;
    progress.runs = 0;
    progress.theme = 0;
    progress.recent = [];
    await progress.load();
    expect(progress.runs, 1);
    expect(progress.food, 1);
    expect(progress.longest, 4);
    expect(progress.theme, 1);
    expect(progress.recent.single, contains('QUIT'));
  });
  testWidgets('statistics menu opens and closes using console buttons', (
    tester,
  ) async {
    await tester.pumpWidget(const SnekApp());
    await tester.pump();
    for (var i = 0; i < GameMode.values.length; i++) {
      await tester.tap(find.byTooltip('Move down'));
      await tester.pump();
    }
    expect(find.text('> STATISTICS'), findsOneWidget);
    await tester.tap(find.byTooltip('Play or pause'));
    await tester.pump();
    expect(find.text('A / B TO RETURN'), findsOneWidget);
    await tester.tap(find.byTooltip('Return to menu'));
    await tester.pump();
    expect(find.text('> STATISTICS'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('console fits small portrait and landscape screens', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [const Size(320, 568), const Size(640, 320)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const SnekApp());
      await tester.pump();

      await tester.pumpWidget(const SizedBox());
    }
  });
}

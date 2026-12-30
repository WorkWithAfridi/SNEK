import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snek/game/domain/snake_engine.dart';
import 'package:snek/main.dart';
import 'package:snek/infrastructure/best_score_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('buffers legal turns and rejects reversals', () {
    final e = SnakeEngine()..start();
    expect(e.turn(Direction.left), false);
    expect(e.turn(Direction.up), true);
    expect(e.turn(Direction.down), false);
    expect(e.turn(Direction.left), true);
    e.step();
    expect(e.direction, Direction.up);
    e.step();
    expect(e.direction, Direction.left);
  });
  test('classic hits walls; infinity wraps', () {
    final classic = SnakeEngine(width: 6, height: 6)..start();
    final infinity = SnakeEngine(width: 6, height: 6, mode: GameMode.infinity)
      ..start();
    for (var i = 0; i < 3; i++) {
      classic.step();
      infinity.step();
    }
    expect(classic.status, RunStatus.lost);
    expect(infinity.status, RunStatus.playing);
    expect(infinity.body.first.x, 0);
  });
  test('growth, score and food occupancy', () {
    final e = SnakeEngine()..start();
    e.food = Point(e.body.first.x + 1, e.body.first.y);
    e.step();
    expect(e.score, 10);
    expect(e.body.length, 4);
    expect(e.body.contains(e.food), false);
    e.pause();
    final before = e.body;
    e.step();
    expect(e.body, before);
    e.resume();
    expect(e.status, RunStatus.playing);
    e.reset();
    expect(e.score, 0);
    expect(e.body.length, 3);
  });
  test('same seed and commands reproduce a run', () {
    final a = SnakeEngine(seed: 97)..start();
    final b = SnakeEngine(seed: 97)..start();
    for (var i = 0; i < 15; i++) {
      if (i == 4) {
        a.turn(Direction.down);
        b.turn(Direction.down);
      }
      a.step();
      b.step();
      expect(a.body, b.body);
      expect(a.food, b.food);
      expect(a.status, b.status);
    }
  });
  test('best scores persist separately per mode', () async {
    SharedPreferences.setMockInitialValues({});
    final store = BestScoreStore.instance;
    await store.save(GameMode.classic, 80);
    await store.save(GameMode.infinity, 40);
    await store.reload();
    expect(store.scores[GameMode.classic], 80);
    expect(store.scores[GameMode.infinity], 40);
  });
  testWidgets('home starts and pauses a run', (tester) async {
    await tester.pumpWidget(const SnekApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('PRESS A TO START'), findsOneWidget);
    // The display is read-only; console controls own menu navigation.
    await tester.tap(find.text('PRESS A TO START'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('PRESS A TO START'), findsOneWidget);
    await tester.tap(find.byTooltip('Move down'));
    await tester.pump();
    expect(find.text('> INFINITY'), findsOneWidget);
    await tester.tap(find.byTooltip('Play or pause'));
    await tester.pump();
    expect(find.text('PRESS A TO START'), findsNothing);
    await tester.tap(find.byTooltip('Play or pause'));
    await tester.pump();
    expect(find.text('PRESS A TO RESUME'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

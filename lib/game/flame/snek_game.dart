import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/game.dart';

import '../domain/snake_engine.dart';

class SnekGame extends FlameGame {
  SnekGame(this.engine, this.onTick, {this.theme = 0});
  int theme;
  Color get accent => [
    const Color(0xffdbff9b),
    const Color(0xffffc66d),
    const Color(0xff82e7ff),
  ][theme % 3];
  final SnakeEngine engine;
  final void Function() onTick;
  double _elapsed = 0;
  @override
  Color backgroundColor() => const Color(0xff101510);
  @override
  void update(double dt) {
    super.update(dt);
    if (engine.status != RunStatus.playing) {
      _elapsed = 0;
      return;
    }
    _elapsed += dt.clamp(0, .25);
    while (_elapsed >= engine.tickSeconds &&
        engine.status == RunStatus.playing) {
      _elapsed -= engine.tickSeconds;
      engine.step();
      onTick();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final cell = math.min(size.x / engine.width, size.y / engine.height);
    final dx = (size.x - cell * engine.width) / 2;
    final dy = (size.y - cell * engine.height) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    final paint = Paint()..color = const Color(0xff202a20);
    for (var y = 0; y < engine.height; y++) {
      for (var x = 0; x < engine.width; x++) {
        canvas.drawCircle(Offset((x + .5) * cell, (y + .5) * cell), .7, paint);
      }
    }
    paint.color = accent.withValues(alpha: .4);
    for (final block in engine.obstacles) {
      final rect = Rect.fromLTWH(
        block.x * cell + 1,
        block.y * cell + 1,
        cell - 2,
        cell - 2,
      );
      canvas.drawRect(rect, paint);
      canvas.drawLine(
        rect.topLeft,
        rect.bottomRight,
        Paint()
          ..color = accent
          ..strokeWidth = 1.5,
      );
    }
    final food = engine.food;
    if (food != null) {
      paint.color = const Color(0xffffcf80);
      canvas.drawCircle(
        Offset((food.x + .5) * cell, (food.y + .5) * cell),
        cell * .32,
        paint,
      );
    }
    final body = engine.body;
    for (var i = body.length - 1; i >= 0; i--) {
      final p = body[i];
      paint.color = i == 0 ? accent : accent.withValues(alpha: .72);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(p.x * cell + 1, p.y * cell + 1, cell - 2, cell - 2),
          Radius.circular(cell * .22),
        ),
        paint,
      );
    }
    final head = body.first;
    paint.color = const Color(0xff172010);
    final d = engine.direction;
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        Offset(
          (head.x + .5 + d.dx * .2 + d.dy * side * .19) * cell,
          (head.y + .5 + d.dy * .2 + d.dx * side * .19) * cell,
        ),
        cell * .065,
        paint,
      );
    }
    canvas.restore();
  }
}

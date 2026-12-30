import 'dart:collection';
import 'dart:math';

enum GameMode { classic, infinity, timeAttack, zen, maze }

extension GameModeRules on GameMode {
  String get label => switch (this) {
    GameMode.timeAttack => 'TIME ATTACK',
    _ => name.toUpperCase(),
  };
  String get description => switch (this) {
    GameMode.classic => 'Solid walls. Growing speed.',
    GameMode.infinity => 'Wrap edges. Avoid your tail.',
    GameMode.timeAttack => '60 seconds. Wrap edges. Score fast.',
    GameMode.zen => 'Slow fixed pace. Wrap edges.',
    GameMode.maze => 'Solid walls and garden obstacles.',
  };
}

enum RunStatus { ready, playing, paused, lost, won }

enum Direction {
  up(0, -1),
  right(1, 0),
  down(0, 1),
  left(-1, 0);

  const Direction(this.dx, this.dy);
  final int dx, dy;
  bool opposite(Direction other) => (index - other.index).abs() == 2;
}

/// Fixed-tick simulation. No Flutter, rendering, storage or wall-clock dependencies.
class SnakeEngine {
  SnakeEngine({
    this.width = 20,
    this.height = 24,
    this.seed = 1,
    this.mode = GameMode.classic,
  }) {
    if (width < 6 || height < 6) {
      throw ArgumentError('Arena must be at least 6 Ã— 6');
    }
    reset();
  }
  final int width, height, seed;
  final GameMode mode;
  late Random _random;
  late List<Point<int>> _body;
  List<Point<int>> get body => List.unmodifiable(_body);
  final Queue<Direction> _inputs = Queue();
  Direction direction = Direction.right;
  RunStatus status = RunStatus.ready;
  Point<int>? food;
  int score = 0, tick = 0;
  double elapsedSeconds = 0;
  int get remainingSeconds => max(0, (60 - elapsedSeconds).ceil());
  Set<Point<int>> get obstacles => Set.unmodifiable(_obstacles);
  final Set<Point<int>> _obstacles = {};
  double get tickSeconds =>
      mode == GameMode.zen ? .26 : max(.065, .19 - score ~/ 50 * .009);
  void reset() {
    _random = Random(seed);
    _body = List.generate(3, (i) => Point(width ~/ 2 - i, height ~/ 2));
    _inputs.clear();
    direction = Direction.right;
    score = 0;
    tick = 0;
    elapsedSeconds = 0;
    _obstacles.clear();
    if (mode == GameMode.maze) {
      for (final x in {width ~/ 4, width * 3 ~/ 4}) {
        for (var y = 2; y < height - 2; y++) {
          if ((y - height ~/ 2).abs() > 2) _obstacles.add(Point(x, y));
        }
      }
    }
    status = RunStatus.ready;
    _spawn();
  }

  void start() {
    if (status == RunStatus.ready) status = RunStatus.playing;
  }

  void pause() {
    if (status == RunStatus.playing) status = RunStatus.paused;
  }

  void resume() {
    if (status == RunStatus.paused) status = RunStatus.playing;
  }

  bool turn(Direction next) {
    if (status != RunStatus.playing || _inputs.length >= 2) return false;
    final previous = _inputs.isEmpty ? direction : _inputs.last;
    if (next == previous || next.opposite(previous)) return false;
    _inputs.add(next);
    return true;
  }

  void step() {
    if (status != RunStatus.playing) return;
    elapsedSeconds += tickSeconds;
    if (mode == GameMode.timeAttack && elapsedSeconds >= 60) {
      elapsedSeconds = 60;
      status = RunStatus.won;
      return;
    }
    if (_inputs.isNotEmpty) direction = _inputs.removeFirst();
    var head = Point(
      _body.first.x + direction.dx,
      _body.first.y + direction.dy,
    );
    tick++;
    if (mode == GameMode.infinity ||
        mode == GameMode.timeAttack ||
        mode == GameMode.zen) {
      head = Point(head.x % width, head.y % height);
    } else if (head.x < 0 ||
        head.y < 0 ||
        head.x >= width ||
        head.y >= height) {
      status = RunStatus.lost;
      return;
    }
    if (_obstacles.contains(head)) {
      status = RunStatus.lost;
      return;
    }
    final growing = head == food;
    // The tail vacates its cell on a non-growing tick.
    if (_body.take(_body.length - (growing ? 0 : 1)).contains(head)) {
      status = RunStatus.lost;
      return;
    }
    _body.insert(0, head);
    if (growing) {
      score += 10;
      _spawn();
    } else {
      _body.removeLast();
    }
  }

  void _spawn() {
    final occupied = {..._body, ..._obstacles};
    final free = <Point<int>>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final p = Point(x, y);
        if (!occupied.contains(p)) free.add(p);
      }
    }
    if (free.isEmpty) {
      food = null;
      status = RunStatus.won;
    } else {
      food = free[_random.nextInt(free.length)];
    }
  }
}

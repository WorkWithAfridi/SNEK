import 'infrastructure/player_progress.dart';

import 'dart:async';

import 'feedback/feedback_service.dart';

import 'package:flame/game.dart' hide Matrix4;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game/domain/snake_engine.dart';
import 'game/flame/snek_game.dart';
import 'infrastructure/best_score_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BestScoreStore.instance.load();
  await PlayerProgress.instance.load();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Color(0x00000000),
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Color(0x00000000),
      systemNavigationBarContrastEnforced: false,
    ),
  );
  unawaited(FeedbackService.instance.initialize());
  runApp(const SnekApp());
}

class SnekApp extends StatelessWidget {
  const SnekApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SNEK',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xff181b18),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xffd5e3cb),
        surface: Color(0xff252a25),
      ),
      textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'monospace'),
    ),
    home: const HandheldScreen(),
  );
}

class HandheldScreen extends StatefulWidget {
  const HandheldScreen({super.key});
  @override
  State<HandheldScreen> createState() => _HandheldScreenState();
}

class _HandheldScreenState extends State<HandheldScreen>
    with WidgetsBindingObserver {
  late SnakeEngine engine;
  late SnekGame game;
  GameMode mode = GameMode.classic;
  final focus = FocusNode();
  final progress = PlayerProgress.instance;
  int selection = 0;
  bool showStats = false, recorded = false;
  String get selectedLabel => selection < GameMode.values.length
      ? GameMode.values[selection].label
      : selection == GameMode.values.length
      ? 'STATISTICS'
      : 'ARENA THEME';
  int run = 0;
  int _lastScore = 0;
  RunStatus _lastStatus = RunStatus.ready;
  final feedback = FeedbackService.instance;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _newGame();
  }

  void _finishRun({bool abandoned = false}) {
    if (recorded || engine.status == RunStatus.ready) return;
    progress.record(engine, abandoned: abandoned);
    recorded = true;
  }

  void _newGame() {
    recorded = false;
    engine = SnakeEngine(
      mode: mode,
      seed: DateTime.now().millisecondsSinceEpoch,
    );
    game = SnekGame(engine, _changed, theme: progress.theme);
    run++;
    _lastScore = 0;
    _lastStatus = RunStatus.ready;
    feedback.setTrack('menu');
  }

  void _changed() {
    if (engine.score > _lastScore) feedback.play(Cue.eat);
    if (engine.status != _lastStatus) {
      if (engine.status == RunStatus.lost) feedback.play(Cue.collision);
      if (engine.status == RunStatus.won) feedback.play(Cue.victory);
    }
    if (engine.status == RunStatus.lost || engine.status == RunStatus.won) {
      _finishRun();
    }
    _lastScore = engine.score;
    _lastStatus = engine.status;
    feedback.setTrack(
      engine.status == RunStatus.ready
          ? 'menu'
          : engine.status == RunStatus.playing
          ? 'game'
          : null,
    );
    final store = BestScoreStore.instance;
    if (engine.score > (store.scores[mode] ?? 0)) {
      store.save(mode, engine.score);
    }
    if (mounted) setState(() {});
  }

  void _primary() {
    if (showStats) {
      setState(() => showStats = false);
      feedback.play(Cue.tap);
      return;
    }
    if (engine.status == RunStatus.ready &&
        selection >= GameMode.values.length) {
      feedback.play(Cue.tap);
      setState(() {
        if (selection == GameMode.values.length) {
          showStats = true;
        } else {
          progress.cycleTheme();
          game.theme = progress.theme;
        }
      });
      return;
    }
    final starting =
        engine.status == RunStatus.ready ||
        engine.status == RunStatus.lost ||
        engine.status == RunStatus.won;
    feedback.play(starting ? Cue.start : Cue.pause);
    setState(() {
      switch (engine.status) {
        case RunStatus.ready:
          engine.start();
        case RunStatus.playing:
          engine.pause();
        case RunStatus.paused:
          engine.resume();
        case RunStatus.lost || RunStatus.won:
          _newGame();
          engine.start();
      }
    });
    _changed();
    focus.requestFocus();
  }

  void _direction(Direction direction) {
    if (engine.status == RunStatus.ready) {
      _selectMode(
        direction == Direction.up || direction == Direction.left ? -1 : 1,
      );
    } else {
      if (engine.turn(direction)) feedback.play(Cue.turn);
    }
  }

  void _selectMode([int delta = 1]) {
    if (showStats) return;
    if (engine.status != RunStatus.ready) return;
    feedback.play(Cue.navigate);
    setState(() {
      selection = (selection + delta) % (GameMode.values.length + 2);
      if (selection < GameMode.values.length) mode = GameMode.values[selection];
      _newGame();
    });
    focus.requestFocus();
  }

  void _secondary() {
    feedback.play(Cue.tap);
    if (showStats) {
      setState(() => showStats = false);
      return;
    }
    if (engine.status == RunStatus.ready) {
      _selectMode();
    } else {
      _finishRun(abandoned: true);
      setState(_newGame);
      focus.requestFocus();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    feedback.suspend(state != AppLifecycleState.resumed);
    if (state != AppLifecycleState.resumed) {
      engine.pause();
      _changed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    feedback.setTrack(null);
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = engine.status;
    final title = switch (status) {
      RunStatus.ready => 'READY TO GROW?',
      RunStatus.paused => 'TAKE A BREATHER',
      RunStatus.lost => 'ONE MORE BITE?',
      RunStatus.won =>
        mode == GameMode.timeAttack ? 'TIME IS UP!' : 'THE WHOLE GARDEN.',
      RunStatus.playing => '',
    };
    return KeyboardListener(
      focusNode: focus,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        final key = event.logicalKey;
        final direction = {
          LogicalKeyboardKey.arrowUp: Direction.up,
          LogicalKeyboardKey.keyW: Direction.up,
          LogicalKeyboardKey.arrowDown: Direction.down,
          LogicalKeyboardKey.keyS: Direction.down,
          LogicalKeyboardKey.arrowLeft: Direction.left,
          LogicalKeyboardKey.keyA: Direction.left,
          LogicalKeyboardKey.arrowRight: Direction.right,
          LogicalKeyboardKey.keyD: Direction.right,
        }[key];
        if (direction != null) _direction(direction);
        if (key == LogicalKeyboardKey.escape ||
            key == LogicalKeyboardKey.keyB) {
          _secondary();
        }
        if (key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.enter) {
          _primary();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xffa6dc36),
        body: ColoredBox(
          color: const Color(0xffa6dc36),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape =
                  constraints.maxWidth > constraints.maxHeight * 1.15;
              return Center(
                child: Container(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,

                  padding: EdgeInsets.fromLTRB(
                    18,
                    MediaQuery.viewPaddingOf(context).top + 10,
                    18,
                    MediaQuery.viewPaddingOf(context).bottom + 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xffd6f79a),
                        Color(0xffa6dc36),
                        Color(0xff72af24),
                      ],
                    ),
                  ),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: Color(0xff20320e)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text(
                              'snek',
                              style: TextStyle(
                                fontSize: 28,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -2,
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (constraints.maxWidth >= 360)
                              const Text(
                                'POCKET ARCADE',
                                style: TextStyle(fontSize: 8, letterSpacing: 2),
                              ),
                            const Spacer(),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xffa8db82),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xffa8db82),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status.name.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 8,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: landscape
                              ? Row(
                                  children: [
                                    Expanded(child: _display(status, title)),
                                    const SizedBox(width: 24),
                                    SizedBox(
                                      width: 260,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: SizedBox(
                                          width: 260,
                                          child: _controls(status),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Expanded(child: _display(status, title)),
                                    const SizedBox(height: 18),
                                    _controls(status),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _display(RunStatus status, String title) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: const Color(0xff28351d),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xff435b2a), width: 2),
      boxShadow: const [
        BoxShadow(color: Color(0x5561872b), offset: Offset(0, 4)),
      ],
    ),
    child: Column(
      children: [
        const Row(
          children: [
            Icon(Icons.circle, size: 6, color: Color(0xffb1d38c)),
            SizedBox(width: 5),
            Text(
              'POWER',
              style: TextStyle(
                color: Color(0xffb8cf97),
                fontSize: 7,
                letterSpacing: 1,
              ),
            ),
            Spacer(),
            Text(
              'DOT MATRIX DISPLAY',
              style: TextStyle(
                color: Color(0xffb8cf97),
                fontSize: 7,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Expanded(
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: const Color(0xff101510),
              border: Border.all(color: const Color(0xff181b18), width: 3),
            ),
            child: Column(
              children: [
                Container(
                  color: const Color(0xffb5c49d),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SCORE ${engine.score.toString().padLeft(4, '0')}',
                        style: const TextStyle(
                          color: Color(0xff293222),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'BEST ${(BestScoreStore.instance.scores[mode] ?? 0).toString().padLeft(4, '0')}',
                        style: const TextStyle(
                          color: Color(0xff293222),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GameWidget(key: ValueKey(run), game: game),
                      ),
                      if (status != RunStatus.playing)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ColoredBox(
                              color: const Color(0xee101510),
                              child: Center(
                                child: SingleChildScrollView(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.gesture,
                                          size: 36,
                                          color: Color(0xffdbff9b),
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          title,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Color(0xffdbff9b),
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        if (status == RunStatus.ready) ...[
                                          _menuPanel(),
                                        ] else ...[
                                          Text(
                                            'SCORE ${engine.score} / LENGTH ${engine.body.length}',
                                            style: const TextStyle(
                                              color: Color(0xffb5c49d),
                                              fontSize: 11,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                        ],
                                        Text(
                                          status == RunStatus.paused
                                              ? 'PRESS A TO RESUME'
                                              : status == RunStatus.ready
                                              ? (showStats
                                                    ? 'A / B TO RETURN'
                                                    : selection <
                                                          GameMode.values.length
                                                    ? 'PRESS A TO START'
                                                    : 'PRESS A TO OPEN')
                                              : 'PRESS A TO RETRY',
                                          style: const TextStyle(
                                            color: Color(0xffdbff9b),
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          status == RunStatus.ready
                                              ? (showStats
                                                    ? 'YOUR OFFLINE PLAY RECORD'
                                                    : selection <
                                                          GameMode.values.length
                                                    ? mode.description
                                                    : selection ==
                                                          GameMode.values.length
                                                    ? 'Personal records and recent runs.'
                                                    : 'A cycles NEON / AMBER / ICE.')
                                              : 'B TO RETURN TO MENU',
                                          style: const TextStyle(
                                            color: Color(0xffb5c49d),
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          mode == GameMode.timeAttack && status != RunStatus.ready
              ? 'TIME ${engine.remainingSeconds}s  •  LENGTH ${engine.body.length}'
              : 'SNEK  •  ${mode.label}  •  LENGTH ${engine.body.length}',
          style: const TextStyle(
            color: Color(0xffb8cf97),
            fontSize: 7,
            letterSpacing: 1.5,
          ),
        ),
      ],
    ),
  );

  Widget _menuPanel() {
    const style = TextStyle(
      color: Color(0xffdbff9b),
      fontSize: 12,
      height: 1.8,
    );
    if (showStats) {
      return Column(
        children: [
          Text('RUNS ${progress.runs}  /  FOOD ${progress.food}', style: style),
          Text(
            'LONGEST ${progress.longest}  /  TIME ${progress.seconds ~/ 60}m',
            style: style,
          ),
          const SizedBox(height: 8),
          ...progress.recent.map(
            (entry) => Text(entry, style: style.copyWith(fontSize: 9)),
          ),
          if (progress.recent.isEmpty)
            const Text('YOUR FIRST RUN AWAITS.', style: style),
        ],
      );
    }
    return Column(
      children: [
        Text(
          '> $selectedLabel',
          style: style.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          '${selection + 1} / ${GameMode.values.length + 2}   D-PAD TO SELECT',
          style: style.copyWith(fontSize: 9),
        ),
        if (selection == GameMode.values.length + 1)
          Text(['NEON', 'AMBER', 'ICE'][progress.theme], style: style),
      ],
    );
  }

  Widget _controls(RunStatus status) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 156,
            height: 144,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x22617e28),
                    border: Border.all(color: const Color(0x33557623)),
                  ),
                ),
                Positioned(
                  top: 0,
                  child: _key(
                    Icons.keyboard_arrow_up,
                    'Move up',
                    () => _direction(Direction.up),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 46,
                  child: _key(
                    Icons.keyboard_arrow_left,
                    'Move left',
                    () => _direction(Direction.left),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 46,
                  child: _key(
                    Icons.keyboard_arrow_right,
                    'Move right',
                    () => _direction(Direction.right),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: _key(
                    Icons.keyboard_arrow_down,
                    'Move down',
                    () => _direction(Direction.down),
                  ),
                ),
                const IgnorePointer(
                  child: Icon(Icons.circle, size: 12, color: Color(0xff536d32)),
                ),
              ],
            ),
          ),
          Column(
            children: [
              _key(
                status == RunStatus.playing ? Icons.pause : Icons.play_arrow,
                'Play or pause',
                _primary,
                action: true,
              ),
              const SizedBox(height: 8),
              Text(
                showStats
                    ? 'A / BACK'
                    : status == RunStatus.ready &&
                          selection >= GameMode.values.length
                    ? (selection == GameMode.values.length
                          ? 'A / OPEN'
                          : 'A / SWITCH')
                    : status == RunStatus.playing
                    ? 'A / PAUSE'
                    : status == RunStatus.paused
                    ? 'A / RESUME'
                    : status == RunStatus.ready
                    ? 'A / START'
                    : 'A / RETRY',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              _key(
                Icons.more_horiz,
                showStats
                    ? 'Return to menu'
                    : status == RunStatus.ready
                    ? 'Next mode'
                    : 'Return to menu',
                _secondary,
                action: true,
              ),
              const SizedBox(height: 6),
              Text(
                showStats
                    ? 'B / BACK'
                    : status == RunStatus.ready
                    ? 'B / NEXT'
                    : 'B / MENU',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  4,
                  (i) => Container(
                    width: 4,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xff587c25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _feedbackToggle(
            'sound',
            feedback.sound,
            Icons.volume_up,
            Icons.volume_off,
          ),
          _feedbackToggle(
            'music',
            feedback.music,
            Icons.music_note,
            Icons.music_off,
          ),
          _feedbackToggle(
            'haptics',
            feedback.haptics,
            Icons.vibration,
            Icons.phonelink_erase,
          ),
        ],
      ),
    ],
  );
  Widget _feedbackToggle(
    String key,
    bool enabled,
    IconData on,
    IconData off,
  ) => IconButton(
    tooltip:
        '${key[0].toUpperCase()}${key.substring(1)} ${enabled ? "on" : "off"}',
    visualDensity: VisualDensity.compact,
    color: const Color(0xff20320e),
    iconSize: 18,
    onPressed: () => setState(() => feedback.toggle(key)),
    icon: Icon(enabled ? on : off),
  );
  Widget _key(
    IconData icon,
    String label,
    VoidCallback onPressed, {
    bool action = false,
  }) => _ConsoleKey(
    icon: icon,
    label: label,
    onPressed: onPressed,
    action: action,
  );
}

class _ConsoleKey extends StatefulWidget {
  const _ConsoleKey({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.action = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool action;
  @override
  State<_ConsoleKey> createState() => _ConsoleKeyState();
}

class _ConsoleKeyState extends State<_ConsoleKey> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.label,
    child: Listener(
      onPointerDown: (_) => setState(() => pressed = true),
      onPointerUp: (_) => setState(() => pressed = false),
      onPointerCancel: (_) => setState(() => pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, pressed ? 3 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.action ? 40 : 10),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff1c2a0f),
              offset: Offset(0, pressed ? 1 : 5),
            ),
          ],
        ),
        child: SizedBox(
          width: 52,
          height: 48,
          child: IconButton(
            onPressed: widget.onPressed,
            style: IconButton.styleFrom(
              backgroundColor: widget.action
                  ? const Color(0xff567d1f)
                  : const Color(0xff2b3b1b),
              foregroundColor: const Color(0xffe0f5b8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.action ? 40 : 10),
                side: const BorderSide(color: Color(0xff698842)),
              ),
            ),
            icon: Icon(widget.icon),
            tooltip: null,
          ),
        ),
      ),
    ),
  );
}

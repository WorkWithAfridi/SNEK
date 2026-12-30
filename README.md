<p align="center"><img src="assets/branding/app-icon-1024.png" width="112" alt="SNEK app icon"></p>

# SNEK — Pocket Snake Arcade

**Eat. Grow. Survive. Repeat.**

An offline Snake game inside an edge-to-edge neon-green handheld console. Built with Flutter and Flame, with a pure Dart simulation, tactile controls, original music and optional haptics.

![SNEK — Retro Snake, five ways to play](play_store/feature-graphic-1024x500.png)

## Play your way

| Mode | Rules |
|---|---|
| Classic | Solid walls, body collisions, gradually increasing speed. |
| Infinity | Wrap across edges; avoid your body. |
| Time Attack | Score within 60 active seconds. Wrap edges; collisions can end the run early. |
| Zen | Slower fixed movement speed with edge wrapping and body collisions. |
| Maze | Solid walls and garden pillars with open passages. |

- Separate saved best scores for every mode.
- Local statistics: runs, food, longest snake, active time and five recent results.
- Neon, Amber and Ice arena palettes, with the neon-green console shell.
- Original menu/game tracks, arcade effects and throttled haptic feedback.
- Independent sound, music and vibration settings saved across restarts.
- Pause/resume, retry, automatic lifecycle pause and responsive portrait/landscape layouts.
- No account or network connection required for core play.

## Screenshots

Actual captures from the app running on an Android device. Store artwork uses the same captures; raw files are in [screenshots/](screenshots/).

| Classic | Time Attack | Maze |
|---|---|---|
| <img src="screenshots/02-classic.png" width="230" alt="Classic gameplay"> | <img src="screenshots/03-time-attack.png" width="230" alt="Time Attack gameplay"> | <img src="screenshots/04-maze.png" width="230" alt="Maze gameplay"> |

| Home | Statistics | Arena palettes |
|---|---|---|
| <img src="screenshots/01-home.png" width="230" alt="Mode selection"> | <img src="screenshots/05-statistics.png" width="230" alt="Run statistics"> | <img src="screenshots/06-themes.png" width="230" alt="Arena palette selection"> |

## Controls

The game display is read-only. Use the console buttons:

| Input | Menu | During a run |
|---|---|---|
| D-pad / arrows / WASD | Browse modes, Statistics and Arena Theme | Steer the snake |
| A / Space / Enter | Start, open statistics or cycle the selected theme | Pause/resume; retry after the result |
| B / Escape / keyboard B | Next menu item, or return from statistics | Quit to the menu |

The three small icons beneath the controls toggle sound effects, music and haptics. Illegal reverse turns are rejected, and up to two legal turns are buffered between ticks.

## Development

The project was validated with Flutter 3.50.1 and Dart 3.14.0. Install Flutter and the relevant platform toolchain, then run:

```sh
flutter pub get
flutter run
```

Android package / Apple bundle identifier: `game.workwithafridi.snek`.

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build web
```

Fourteen tests cover movement, input buffering, wrapping, growth, deterministic runs, timed play, Maze reachability, persistence, feedback, console navigation and compact layouts. Android debug and web builds have passed in development; the latest icon build is Android. Other host targets retain platform scaffolding and require their own validation. Physical-device performance and haptic/audio tuning remain release playtest work.

Android release signing reads `E:/Developer/signingbackup/SNEK/key.properties` by default (resolved relative to the Android project). The keystore, credentials, certificate and backup notes live in that external folder. Set `SNEK_SIGNING_PROPERTIES` to use another location, including CI. Paths in `storeFile` resolve relative to the properties file. See [android/key.properties.example](android/key.properties.example) for the format; keep all real signing material outside source control. Build the signed bundle with `flutter build appbundle --release`. iOS/macOS builds require macOS and appropriate signing.

## Project structure

```text
lib/
  main.dart                       # Console shell, input, menus and lifecycle
  game/domain/snake_engine.dart   # Pure Dart fixed-tick game rules
  game/flame/snek_game.dart       # Flame loop and renderer
  feedback/                       # Pooled effects, music and haptics
  infrastructure/                 # Best scores, progress and settings
assets/
  audio/                          # Bundled offline music and effects
  branding/                       # Original SNEK icon masters
screenshots/                      # Raw captures from the running app
play_store/                       # Upload-ready PNGs, SVG sources and guide
```

The platform scaffolding and feedback/persistence patterns were adapted from the local Flutris project. Audio provenance is documented in [assets/audio/SOURCES.md](assets/audio/SOURCES.md).

Runs that finish or are quit through B are recorded once. An OS kill mid-run is not logged as a completed run. Progress is local; account sync, global leaderboards, daily challenges, multiplayer and monetization are not implemented.

## Store assets and roadmap

[Play Store upload guide and listing copy](play_store/UPLOAD_GUIDE.md) · [Asset ZIP](play_store/snek-play-store-assets.zip) · [Development plan](DEVELOPMENT_PLAN.md) · [Product brief](SNEK_PRODUCT.md)

The store pack contains six 1080×1920 promotional screenshots, a 512×512 icon and a 1024×500 feature graphic. Editable SVG layouts and their build script are included. The icon was created with the built-in image-generation tool; the promos preserve real app captures inside code-authored layouts. See [brand prompt](assets/branding/GENERATION.md).

Next priorities: versioned daily challenges, additional validated Maze levels, and Survival mode.

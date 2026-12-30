# SNEK development plan

## Flutris analysis and reuse
Flutris uses Flutter 3.50 / Dart 3.14, Flame 1.38, and shared_preferences. Its main UI is a responsive handheld in lib/ui/handheld_screen.dart: a display above tactile controls, safe-area handling, keyboard/game input adapters, and HUD updates separated from frame rendering. The shell is custom Flutter rather than a reusable ZORA component library. Game flow, HUD, feedback cues, hints, and overlays are coupled to Tetris.

Copied: Android/iOS/desktop/web platform scaffolding, Gradle release-signing guard and example configuration, lint settings, gitignore, and best-score persistence adapter (updated namespace and mode type). Preserved the handheld display/control layout in a new monochrome shell. Replaced all Tetris logic with an independent Dart Snake simulation. Audio and Flutris branding assets were not imported into the gameplay layer. Platform launcher icons remain inherited placeholders pending original SNEK artwork.

## Milestone 1 — playable foundation (implemented)
- Pure Dart fixed-tick engine with seeded food, Classic/Infinity, two-input queue, growth, scoring, acceleration, tail-aware collisions and full-board win handling.
- Flame renderer, responsive arena, Flutter HUD and handheld controls.
- Swipe, keyboard, D-pad, pause/resume/retry, lifecycle pause.
- Offline per-mode personal best using adapted Flutris storage.
- Platform identities changed to game.workwithafridi.snek where bundle/application identifiers apply.

## Milestone 2 — polish and release readiness
- Original SNEK launcher/splash artwork; finish ZORA tokens and home/settings components.
- Small-screen and landscape control layout; input sensitivity and accessibility settings.
- Interpolated movement, reduced-motion setting, collection/collision effects and optional original sound effects.
- Countdown and focus-loss handling; device playtests and mobile performance profiling.
- Expand collision/full-board and lifecycle integration tests; validate actual Android/iOS hardware.
- Configure SNEK signing independently; audit platform metadata, privacy text and release artifacts.

## Milestone 3 — offline progression
- Versioned replay input log and stable versioned RNG (Dart Random is sufficient for same-runtime seeded tests, not a cross-version replay format).
- SQLite repository for run history, statistics and achievements.
- Theme studio, Maze, Retro and Time Attack.

## Milestone 4 — optional services and expansion
- Daily seed/rules, server-validated leaderboards, optional accounts.
- Battle, controllers, TV, monetization and multiplayer feasibility.

## Current limits
This is an initial playable milestone, not completion of the full product brief. No online services, billing, analytics, audio, replay viewer or extra modes are presented as shipped. Smooth interpolation, countdown and broader settings remain follow-up work. Desktop platforms were copied but require their host toolchains; iOS/macOS require macOS. Android release builds intentionally require separate signing configuration.

## Validation record
- flutter analyze: clean.
- flutter test: 6 passing simulation, persistence and widget tests.
- flutter build web: passed, including Wasm dry run.
- flutter build apk --debug: passed. Disabled Kotlin incremental compilation after a cache-close failure in shared_preferences_android. Hardware playtesting still required.

## Offline expansion — implemented
- Time Attack: sixty seconds of active simulation time, edge wrapping, body collisions, timer HUD and result screen. Pauses do not consume time; collisions can end a run early.
- Zen: fixed slow movement, edge wrapping and normal body collision rules.
- Maze: static garden pillars with open passages; collision/food occupancy and complete free-cell reachability are tested.
- Console menu: bidirectional D-pad selection, A confirms, B advances or returns. Display remains read-only. No duplicate bottom game controls.
- Saved statistics: completed/quit runs with movement, food count, longest snake, active simulation time and five recent results. Abandoned runs count once when returning through B; an OS kill is not recorded as a completed run.
- Three saved arena palettes: Neon, Amber, Ice. Neon-green shell remains unchanged.
- Validation: 14 tests pass, clean analyzer, small portrait/landscape layouts tested.

## Next priority — modes and challenges (user selected)
1. Daily challenge with a versioned stable RNG, UTC seed/rules and separate challenge records.
2. Multiple validated handcrafted Maze levels and progression.
3. Survival shrinking arena with deterministic warning/collision rules.
4. Achievements for mode-specific accomplishments; replay/ghost support after versioned replay data exists.

These next-priority items are planned, not implemented by the offline expansion.

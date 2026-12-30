# SNEK — Product Specification

**Tagline:** Eat. Grow. Survive. Repeat.  
**Store title proposal:** SNEK — Modern Snake Arcade  
**Status:** Product concept / proposed roadmap  
**Stack:** Flutter + Flame · Pure Dart simulation  
**Product model:** Offline-first, free with optional premium content

## 1. Product vision

Reimagine the classic Nokia Snake as a polished, playful, cross-platform arcade game. Preserve the immediately understandable core loop while adding competitive modes, satisfying motion, customization, progression and replayability. SNEK should be lightweight, responsive, accessible and playable without an account or internet connection.

### Product principles
- Gameplay first: responsive controls and predictable collision rules.
- Easy to learn, difficult to master.
- Short sessions with meaningful replay value.
- Authentic Classic mode, with experimental mechanics isolated to other modes.
- Premium minimalist application shell using ZORA design principles.
- No pay-to-win mechanics or mandatory registration.
- Platform-independent game logic and input abstraction.

## 2. Target platforms

| Platform | Controls |
|---|---|
| Android / iOS | Swipe, tap-direction controls, virtual D-pad |
| Windows / macOS / Linux | Arrow keys, WASD |
| Web | Keyboard and touch |
| Android TV / Google TV | Remote D-pad, focus-based navigation |
| Supported game controllers | D-pad and analog stick |

Mobile is the initial release priority; desktop, web and TV are expansion targets. Validate controller and platform support before promising releases.

## 3. Core gameplay

The snake advances automatically on a grid. Players change direction, collect food, grow longer and accumulate points. Collisions with the snake body, walls or obstacles end the run according to the selected mode. Speed increases gradually in standard competitive modes.

### Rules and configuration
- Prevent immediate 180-degree reversal into the body.
- Buffer valid directional inputs between simulation ticks.
- Spawn food only in valid, unoccupied cells.
- Handle full-board completion as a win rather than attempting an impossible spawn.
- Support pause, resume, restart, countdown and game-over states.
- Configure grid dimensions, starting length, movement speed, acceleration, food values and obstacle layouts per mode.
- Use separate leaderboard categories for materially different rules or difficulty settings.
- Keep scoring and balancing configurable; exact values require playtesting.

## 4. Game modes

| Mode | Mechanics | Release priority |
|---|---|---|
| Classic | Traditional Snake; walls and body collisions; increasing speed; no power-ups | MVP |
| Infinity | Wrap across opposite arena edges; body collisions remain | MVP |
| Maze | Handcrafted levels with obstacles, narrow passages and increasing complexity | Phase 2 |
| Time Attack | Maximize score within 30, 60 or 120 seconds; reward combos and aggressive play | Phase 2 |
| Retro 1997 | Nokia-inspired monochrome LCD visuals, pixelated motion, retro audio and classic controls | Phase 2 |
| Battle | Compete against AI snakes for food and survival in a shared arena | Phase 3 |
| Hardcore | Higher speed, unforgiving rules and no assists | Later |
| Zen | Relaxed pacing and configurable low-pressure rules | Later |
| Daily Challenge | Shared deterministic seed and rules for all players on a given day | Phase 3 |
| Survival | Arena progressively shrinks, increasing difficulty | Later |
| Local Multiplayer | Multiple players compete on one device using supported independent inputs | Phase 4 |
| Online Multiplayer | Real-time remote competition | Phase 4 / exploratory |

Maze levels may include handcrafted and procedurally generated layouts. Validate generated maps for reachability and fairness. Battle and multiplayer collision resolution must be deterministic and clearly communicated.

## 5. Power-ups and special food

Enable these only in appropriate arcade modes; Classic remains authentic. Communicate active effects using icons, text, duration indicators and audio/haptics, not color alone.

| Item | Effect |
|---|---|
| Double Points | Temporarily doubles earned points |
| Speed Boost | Temporarily increases movement speed |
| Slow Motion | Temporarily slows gameplay |
| Ghost | Temporarily permits passage through obstacles and the snake body |
| Shrink | Removes several body segments, respecting minimum length |
| Magnet | Attracts nearby food using defined grid rules |
| Shield | Protects against one collision |
| Golden Food | Rare food with a substantially higher point value |
| Time Freeze | Temporarily pauses the countdown in timed modes |

Define duration, rarity, stacking, cooldown, expiry and collision recovery rules before shipping. Ensure Ghost expiry and Shield activation cannot leave the snake in an invalid state. Competitive categories must use identical power-up rules.

## 6. Visual identity and design system

**Brand:** SNEK — playful, short and recognizable. A compact geometric snake mark, bold wordmark and restrained arcade personality are proposed. Name and trademark availability have not been verified.

Use ZORA for the application shell: monochrome semantic tokens, black primary surfaces in dark mode, inverse light mode, strong typography, spacing-led hierarchy, consistent components and motion. Game arenas may use independent theme palettes, including neon accents; this is a deliberate separation from the grayscale shell.

### Theme collection

| Theme | Arena | Grid | Snake | Food |
|---|---|---|---|---|
| Monochrome | #111111 | #292929 | #FFFFFF | #AAAAAA |
| Neon | #111111 | #292929 | #C6F000 | #FFFFFF |
| Nokia | #9BAA79 | #89996B | #293222 | #293222 |
| Paper | #F1EFE6 | #D8D5CA | #252525 | #9C6150 |
| Cyberpunk | #170D26 | #302043 | #E879F9 | #22D3EE |
| Ocean | #071D2A | #163744 | #5EEAD4 | #FFFFFF |
| AMOLED | #000000 | #171717 | #888888 | #FFFFFF |
| Sunset | #2A151B | #492B30 | #FDBA74 | #FB7185 |
| Game Boy-inspired | #C4CFA1 | #AAB78A | #45563B | #45563B |

Themes can customize snake appearance, food, arena, sound effects, particles and game-over animations. Offer pixelated and smoothly interpolated visual styles. Use original assets and audio rather than copying proprietary retro branding or sounds. Validate contrast and distinguish food, hazards and snake segments by shape as well as color.

### Motion and feedback
- Smooth grid-to-grid interpolation without changing simulation rules.
- Satisfying food collection, growth and combo feedback.
- Subtle particles, score animations, collision feedback and transitions.
- Optional haptics, sound effects and background music.
- Reduced-motion mode and configurable feedback intensity.

## 7. Screens and navigation

| Screen | Content and actions |
|---|---|
| Home | SNEK branding, personal best, Play Now, game modes, settings |
| Mode selection | Mode cards, descriptions, difficulty and rules |
| Gameplay | Arena, score, best score, level, length, speed, timer where applicable, pause |
| Pause | Resume, restart, settings, quit |
| Game over / victory | Final score, personal best, rewards, retry, replay, share |
| Level selection | Maze progression, unlocked levels, completion status |
| Leaderboards | Personal, global and weekly rankings; mode filters |
| Achievements | Milestones, progress and rewards |
| Customization studio | Theme and skin preview, equip, unlock |
| Statistics | Runs, scores, survival time, food collected, trends |
| Settings | Input, accessibility, sound, haptics, themes, privacy and optional account |
| Daily challenge | Current challenge, rules, remaining time, results |
| Replay viewer | Play, pause, scrub or change playback speed |

Suggested main navigation: Home, Leaderboards, Customization, Statistics. Settings accessible from Home. Adapt navigation and focus behavior for TV, desktop and mobile rather than stretching a mobile layout.

### Home concept
Black or light monochrome surface, prominent SNEK wordmark, stylized snake hero, personal-best card, primary Play Now action and secondary Game Modes action.

### Gameplay concept
Minimal HUD above a high-contrast grid; score and best score prominent, with mode, level, length and speed as secondary information. Keep controls outside the arena when appropriate. Show swipe guidance on first play. Pause and audio controls must remain accessible.

## 8. Progression and retention

| Feature | Purpose |
|---|---|
| Daily challenges | Fresh shared gameplay every day |
| XP and player levels | Long-term progression |
| Unlockable snake skins and themes | Cosmetic personalization |
| Achievements | Reward meaningful milestones |
| Daily streaks | Encourage repeat play without punitive loss mechanics |
| Global leaderboards | Competitive gameplay |
| Weekly tournaments | Recurring competition |
| Ghost replay | Compete against a previous personal best |
| Shareable scorecards | Organic discovery and social sharing |
| Detailed statistics | Track improvement |
| Procedural maps | Replayability beyond handcrafted levels |
| Seed-based challenges | Reproducible, comparable arenas |

Example achievements: first run, first personal best, long snake, maze completion, survival milestone and daily challenge completion. Exact thresholds, XP curves and unlock costs remain balancing decisions. Cosmetic rewards must not change competitive performance.

## 9. Replay system

Record the initial seed, ruleset/version, configuration and accepted directional inputs indexed by simulation tick. Reconstruct runs without storing video. Support playback controls, personal-best ghosts and optional sharing of compact replay data. Preserve compatibility by versioning simulation rules and random-number generation. A ghost is a non-colliding visual reference unless a specific mode defines otherwise. Replay data alone does not prove that a competitive score is legitimate.

## 10. Controls and accessibility

- Swipe anywhere, tap-direction controls and optional virtual D-pad.
- Keyboard, remote and controller mappings through a common input abstraction.
- Configurable swipe sensitivity, handedness and control placement.
- Adjustable game speed and grid size for nonstandard/custom sessions.
- Haptic feedback, sound/music volume and mute controls.
- Reduced motion, high contrast, non-color-only cues and readable typography.
- Accessible labels, keyboard focus, remote navigation and adequate touch targets.
- Automatically pause on supported lifecycle interruptions; define fair competitive handling.

## 11. Technical stack

| Technology | Responsibility |
|---|---|
| Flutter | Application shell, navigation, HUD and settings |
| Flame | Game loop integration, rendering, effects and input adapters |
| flame_audio | Game audio |
| flutter_bloc | Application-level state management |
| GetIt | Dependency injection |
| Drift / SQLite | Local history, statistics, progression and replay metadata |
| SharedPreferences | Lightweight user settings |
| Firebase Crashlytics | Crash reporting on supported platforms |
| Firebase Analytics | Optional gameplay analytics on supported platforms |
| Firebase Auth | Optional online player accounts |
| Cloud Firestore | Online leaderboards and challenge data |
| RevenueCat | Optional premium purchases on supported platforms |

Verify package compatibility for each target. Use adapters and graceful fallbacks where Firebase, billing or audio features are unavailable. The core game must not depend on these services.

## 12. Architecture

Use Clean Architecture with MVVM-style presentation boundaries and a pure Dart game engine independent of Flutter and Flame. BLoC/Cubit can implement presentation state holders; avoid redundant state-management layers.

```mermaid
flowchart TD
  UI[Flutter presentation: menus, settings, HUD] --> APP[Application use cases and state]
  FLAME[Flame rendering and input adapters] --> ENGINE[Pure Dart simulation]
  APP --> ENGINE
  APP --> REPO[Repository interfaces]
  REPO --> LOCAL[SQLite and preferences adapters]
  REPO --> ONLINE[Optional online service adapters]
```

Suggested project structure:

```text
lib/
  app/                 # bootstrap, routing, DI, lifecycle
  core/                # shared utilities and contracts
  design_system/       # ZORA tokens, components, motion
  game/
    domain/            # grid, snake, food, rules, collision, scoring
    application/       # session controller, commands, replay orchestration
    flame/             # rendering, input, effects, audio adapters
  features/
    home/
    modes/
    gameplay/
    progression/
    customization/
    challenges/
    leaderboard/
    statistics/
    replays/
    settings/
  infrastructure/      # persistence, analytics, billing, online adapters
```

### Simulation and performance
- Fixed-timestep simulation with interpolated rendering.
- Seeded random number generation and deterministic event ordering.
- Grid-based collision detection; use efficient occupancy tracking.
- Buffered inputs with validation at tick boundaries.
- Keep frame-level state out of Flutter widget rebuilds; publish HUD updates only when needed.
- Avoid unnecessary per-frame allocations; profile on low-end devices and TV hardware.
- Support responsive arena scaling without changing logical grid dimensions during a run.
- Aim for smooth 60 FPS on supported devices; validate rather than assume performance.

### Persistence and online integrity
Persist settings, best scores, run history, achievements, unlocks and replay data locally. Optional online features synchronize through repository adapters. Queue eligible offline submissions and retry safely. Use authenticated, server-validated leaderboard submissions, rate limits and appropriate Firestore security rules; never trust arbitrary client-written scores. Version challenge rules and use a consistent server-defined daily boundary. Keep core play available during outages.

### Testing
Unit-test movement, reversals, buffered input, wall wrapping, collision ordering, growth, full-board completion, scoring, power-ups and deterministic replay. Test persistence, lifecycle pause/resume, input adapters and responsive layouts. Run integration tests for the main play/retry loop and optional online features. Profile frame pacing, memory and battery consumption on representative devices.

## 13. Monetization

| Revenue source | Approach |
|---|---|
| Rewarded ads | Optional revive in eligible casual modes only |
| Premium upgrade | One-time ad removal |
| Cosmetic packs | Exclusive visual and audio customization |
| Supporter edition | One-time purchase with exclusive cosmetics |

No mandatory ads, forced registration or paid competitive advantages. Revived runs must be excluded from unassisted rankings or placed in a separate category. Offline play remains available. Restore purchases where supported. Advertising and billing providers are not yet selected; confirm platform policies, consent and privacy requirements before integration.

## 14. Analytics and success metrics

Track privacy-conscious events such as game start/end, mode selection, retry, challenge completion, theme unlock and optional purchase. Measure first-run completion, retry rate, session length, D1/D7 retention, mode popularity, crash-free sessions and frame performance. Establish targets after baseline playtesting. Avoid collecting unnecessary personal data; provide appropriate disclosures and consent controls.

## 15. Development roadmap

### Phase 1 — Core game (MVP)
- [ ] Pure Dart game engine
- [ ] Flame rendering and input
- [ ] Classic and Infinity modes
- [ ] Scoring and collision detection
- [ ] Pause, restart and game over
- [ ] Local high scores

### Phase 2 — Premium experience
- [ ] ZORA-based application UI
- [ ] Smooth movement and particle effects
- [ ] Haptic feedback and sound design
- [ ] Retro, Maze and Time Attack modes
- [ ] Unlockable themes and skins
- [ ] Statistics and achievements

### Phase 3 — Competitive features
- [ ] Daily seeded challenges
- [ ] Global leaderboards and weekly challenges/tournaments
- [ ] Replay and ghost system
- [ ] AI-controlled opponents / Battle mode
- [ ] XP, player levels and streaks
- [ ] Shareable scorecards

### Phase 4 — Expansion
- [ ] Android and iOS production release / wider rollout
- [ ] Windows, macOS and Linux support
- [ ] Android TV and controller support
- [ ] Optional monetization
- [ ] Local multiplayer
- [ ] Online multiplayer feasibility and implementation

### Additional backlog
- [ ] Web distribution
- [ ] Hardcore, Zen and shrinking-arena Survival modes
- [ ] Procedural maze generation
- [ ] Arcade power-up system and balancing
- [ ] Optional account synchronization

## 16. MVP acceptance criteria

- A new player can start a game without registration or network access.
- Classic and Infinity rules are distinct, deterministic and correctly implemented.
- Input is responsive and illegal reversals are rejected.
- Food never spawns inside occupied or invalid cells.
- Score, growth, collisions, pause and restart behave consistently.
- Personal best survives app restart.
- The game handles lifecycle interruptions and screen-size changes safely.
- Core simulation tests pass and representative mobile builds are playable.
- No mandatory ads, purchases or online dependencies block the core experience.

## 17. Open decisions and assumptions

SNEK is the selected name. All other features are proposals, not claims of implementation. Mobile-first delivery, ZORA application styling, offline-first architecture and optional monetization are recommended defaults. Exact scoring, grid sizes, power-up timings, difficulty curves, unlock thresholds, prices, service providers, platform release order and multiplayer networking remain subject to approval and playtesting. Name availability, licensing, package compatibility and store compliance require verification. Prioritize movement quality, animation, audio and replayability before expanding multiplayer scope.

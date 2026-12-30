# Release notes

## v0.1.0 (build 1)

SNEK's first Android release brings classic Snake to a neon-green pocket console.

- Five offline modes: Classic, Infinity, Time Attack, Zen and Maze.
- Tactile D-pad and A/B controls, with keyboard support.
- Original arcade music, sound effects and optional haptic feedback.
- Neon, Amber and Ice arena palettes.
- Saved best scores for each mode, personal statistics and recent runs.
- Pause/resume, retry and automatic pause during app interruptions.
- New SNEK app icon and responsive portrait/landscape console layouts.
- Play without an account or network connection.

### Build and validation

- Android application ID: `game.workwithafridi.snek`.
- Signed release AAB built successfully; signature verified against the upload certificate.
- Android release signing loads credentials from an external backup folder, with `SNEK_SIGNING_PROPERTIES` available for other machines and CI.
- Keystores and credential files are excluded from Git; only configuration, placeholders and documentation are committed.
- Static analysis is clean and all 14 tests pass from the latest validation. Hardware audio/haptic tuning remains a playtest task.

### Google Play “What's new”

Welcome to SNEK!

Play five offline modes: Classic, Infinity, Time Attack, Zen and Maze. Enjoy a neon-green retro console with D-pad controls, original music and optional haptics. Switch arena colors, save personal bests, and track your recent runs. No account required.

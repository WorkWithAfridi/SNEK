# Google Play assets — SNEK

Upload-ready exports:

| File | Size | Use / suggested alt text |
|---|---|---|
| app-icon-512.png | 512 × 512 | Neon geometric snake on a dark background. |
| feature-graphic-1024x500.png | 1024 × 500 | Retro Snake arcade with a neon-green handheld and Maze gameplay. |
| 01-pocket-arcade.png | 1080 × 1920 | Classic Snake gameplay with a tactile D-pad and A/B console controls. |
| 02-time-attack.png | 1080 × 1920 | Time Attack gameplay with a sixty-second timer. |
| 03-maze.png | 1080 × 1920 | Snake navigating the garden pillars in Maze mode. |
| 04-five-modes.png | 1080 × 1920 | Mode selection on the SNEK pocket console. |
| 05-statistics.png | 1080 × 1920 | Offline run statistics and recent game results. |
| 06-palettes.png | 1080 × 1920 | Arena palette selection with Neon, Amber and Ice options. |

Upload 01–06 in order under phone screenshots. Icon is RGBA PNG under 1 MB. Feature graphic and screenshot posters are RGB PNG with no alpha. Keep raw Android captures in screenshots/ for an alternative unframed listing treatment; the promotional layouts only clip system bars and uniformly scale the original capture. No scores or gameplay have been invented or painted over.

Official requirements checked on 2026-12-30: https://support.google.com/googleplay/android-developer/answer/9866151?hl=en
Final listing approval and eligibility remain Google Play decisions. No Play Console account changes or publishing were performed.

## Rebuild the promo graphics

The editable SVG sources in sources/ embed the real captures and preserve the layout. Regenerate from the project root:

```sh
npm install --prefix .tools @resvg/resvg-js
node scripts/build-store-assets.cjs
```

The source script produces opaque SVG designs. Convert exported PNGs to RGB before uploading if your SVG renderer encodes an alpha channel. Do not upscale the raw captures as evidence of tablet/TV support.

## Store copy

Title: SNEK — Pocket Snake Arcade

Short description: Retro Snake with tactile controls, five modes, saved scores and offline play.

Full description:

Eat. Grow. Survive. Repeat.

SNEK brings Snake to a neon-green pocket console with a tactile D-pad, A/B controls, original arcade tracks and optional haptic feedback.

Choose your run: Classic has solid walls and rising speed. Infinity wraps around the arena. Time Attack challenges you to score within sixty active seconds. Zen keeps a slower fixed pace. Maze adds garden obstacles and tight turns.

Keep personal bests for each mode, review your recent runs and statistics, and choose Neon, Amber or Ice arena colors. Sound effects, music and vibration can be switched independently.

Play offline without registration. Scores, preferences and run records are stored on your device.

More modes and challenges are planned; only the five modes above are included in this build.

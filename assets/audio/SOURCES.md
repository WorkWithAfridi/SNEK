# Audio sources

menu.wav and game.wav: original instrumental tracks generated with Sound for SNEK, 32 seconds each. Runtime exports are mono 24 kHz WAV with short boundary fades. Original stereo WAVs and matching continuation files are preserved locally in .audio_sources (excluded from Git and app bundling).

tap.wav, navigate.wav, pause.wav: usable excerpts from an original Sound-generated arcade effect sheet, trimmed to separate cues with boundary fades. Other requested slots were silent and were discarded.

turn.wav, eat.wav, start.wav, collision.wav, victory.wav: reused from the authorized local Flutris asset library (move.wav, line_clear.wav, level_up.wav, game_over.wav, victory.wav respectively).

Audio is pooled through flame_audio; unsupported audio/haptics fail gracefully. Music switches are serialized, and music stops when paused, at game over, or during lifecycle interruption. Settings persist independently in SharedPreferences. Seamless musical looping and device haptic feel need hardware audition/playtesting.

# Changelog — tok-native-ide

Family versioning: semver by stage/round (patch = small
bugfixes, minor = bigger features, major = breaking), family
version recorded in `VERSION`. Full family changelog:
tok-lang `CHANGELOG.md`.

## 0.3.1 — 2026-12-21

- Bright & Cool restyle (Erin, 2026-12-21): Vibrant Blue
  `#0339F8`, Vibrant Indigo `#3C40C6`, Violet `#8F00FF`,
  Turquoise `#40E0D0`, indigo depth `#4B0082`, muted turquoise
  `#2EB8A8` over cool greys `#101014`–`#F4F4F8`, replacing the
  old Pluto greys. New horizontal gradient helper (RGB
  interpolation, ~4px `XFillRectangle` strips) for the top bar,
  Run/accent buttons (Vibrant Blue→Violet, turquoise edge),
  selected example (calm indigo→deep violet, turquoise edge;
  unselected rows the same gradient darkened), pane/AI headers,
  dialog border and status bar (indigo→depth, turquoise edge).
  Syntax colours from the palette, readable on dark: keywords
  Vibrant Blue tint, types turquoise, strings muted turquoise,
  numbers violet tint, comments cool grey. Colour only — layout,
  keys and behaviour unchanged. Selftest 146 PASS (2 new
  gradient/syntax checks); Xvfb screenshots eyeballed (main +
  AI panel).

## 0.3.0 — 2026-12-21

Family minor bump to 0.3.0.

- Shortcut hints pinned to the bottom of the left rail
  (Erin design), divider above them; examples get the space
  above and scroll (wheel + scrollbar) if they overflow.
  Selftest 144 PASS; Xvfb proof at 900px and 360px heights.
- Examples rail restored to all nine tok-lang examples:
  `structs` back (Erin on-box regression), `errors` and
  `floats` added, embedded and Run-proven. Regression
  selftest checks assert each is present. Selftest 135 PASS.

## 0.2.0 — 2026-12-15

- DeepSeek AI provider (`TOK_AI_PROVIDER=deepseek`,
  OpenAI-compatible `https://api.deepseek.com/chat/completions`,
  default `deepseek-flash`, `DEEPSEEK_API_KEY` fallback, key
  header-only) plus five model presets in the setup text/README
  (Claude Opus 5.5, GPT-6.2 Sol, Claude Fable 5.2, Gemini 4 Neon,
  DeepSeek V4.1 Flash — standard API IDs, model stays editable).
  Selftest 128 PASS; mock-server proven, live key proof owed.
- Google Gemini AI provider (`TOK_AI_PROVIDER=gemini`, default
  `gemini-2.5-flash`, key header-only via mode-600 curl config,
  thought parts skipped). Mock-server proven,
  live key proof owed.
- Undo/redo ring, selection, X clipboard, F12 go-to-definition
  (current file), tokpack-style packed AI context.
- `--version`; selftest 128 PASS. XWayland clipboard bridging
  still needs on-box proof.

## 0.1.0 — 2026-12-15

First packaged release, as part of the unified `tok` package.
See tok-lang `CHANGELOG.md` for the family entry.

### Fixed (unreleased)
- Examples rail scrolls: wheel over the rail, visible scrollbar
  with click-to-jump thumb track, shortcut hints reachable below
  the fold; all nine examples reachable at small window heights.
  `TOK_IDE_H` overrides window height for small-screen proof.

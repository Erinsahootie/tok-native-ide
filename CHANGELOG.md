# Changelog — tok-native-ide

Family versioning: semver by stage/round (patch = small
bugfixes, minor = bigger features, major = breaking), family
version recorded in `VERSION`. Full family changelog:
tok-lang `CHANGELOG.md`.

## 0.4.2 — 2026-12-23

- Licence changed to GPL-3.0-or-later (keeping stuff open over maximum adoption). See LICENSE.

## 0.4.0 — 2026-12-22

Family minor bump to 0.4.0. Ghost autocomplete ships
flag-off by default (push-text-down also off); nothing
probes or runs until explicitly enabled.

- Ghost push-text-down prototype (round AK 2026-12-22):
  `push=1` / `TOK_IDE_AI_PUSH=1`, **default off** (round-AI
  overdraw unchanged, demo screenshot pixel-identical).
  Ghost lines 2+ become virtual rows: real lines below
  the cursor + their numbers shift down, clip at pane
  bottom, shift back on accept/dismiss; click inverse
  maps virtual rows to the cursor line and below-rows
  back up. Pure allocation-free geometry
  (`ghost_push_rows`/`ghost_row_shift`/`ghost_click_line`),
  strict config (bad = off + named reason), status names
  `push` only when on. `--demo-ghost-push` labelled stub
  (`ghost-push.png`). Selftest 207→216 PASS. Flag off
  by default. Overdraw-vs-push + suffix behaviour
  are the maintainer's feel call. Quiet-latency round skipped
  again (load1 > 1).

- Multi-line ghost render + format/profile config
  (rounds AI+AJ 2026-12-22): quiet-latency round skipped
  (sandbox load1 ~2.0 > 1, numbers would not be quiet).
  AI: up to 6 ghost lines render (was first-line only) —
  line 1 at the cursor, later lines at the editor margin
  with their own indent (tab = 2 cols), clipped to pane
  width and rows below the cursor, `...` when cut,
  editor-bg fill behind ghost text only; pure
  allocation-free line geometry, Tab still accepts all
  in one undo delta. `--demo-ghost-multi` labelled stub
  screenshot (`ghost-multi.png`); real L2R ghost shot
  `ghost-l2r-cache.png`. AJ: `profile=` / `format=` /
  `cache_lam=` in ghost.conf + `TOK_IDE_AI_PROFILE` /
  `TOK_IDE_AI_FORMAT` / `TOK_IDE_AI_CACHE_LAM` env,
  strict (bad = off + named reason, `--ghost-test`
  prints it). Default unchanged PSM + cache 0 (command
  byte-identical `16 psm 4 0`); `profile=l2r-cache`
  (round-Q L2R + cache lam=0.08) is explicit opt-in
  only, status bar names pack + profile. Real-elf proof
  both profiles; flag-off still probes/runs nothing.
  Selftest 196→207 PASS. Flag off by default.
  Default flip + render feel still the maintainer's call.
- Ghost elf subprocess (slice 4, round AG 2026-12-22):
  real Q2 backend behind the slice-3 state machine, flag
  still **off by default** and flag-off probes/runs
  nothing. Background `--greedy-fim` (PSM cap16,
  no_repeat 4) with per-pid-per-gen /tmp prefix/suffix/
  result files (user text never in the shell command;
  elf/pack paths charset-validated), 25 ms result poll on
  the loop wakeup, 2000 ms default timeout abandoning the
  generation (late results never show; per-request tokens
  discard stale), discovery via `elf_path=`/`pack_path=`
  or `TOK_IDE_AI_ELF`/`TOK_IDE_AI_PACK` (explicit missing
  = unavailable, no silent model switch) else candidate
  names beside the IDE / `../tok-ai-model/` /
  `~/.config/tok-ide/`, status line names the live pack.
  `--ghost-test <prefix> [suffix]` headless proof;
  `--demo-ghost` shows the real ghost when discoverable
  (labelled stub otherwise). Selftest 186→196 PASS.
  Flag off by default. On-box latency/feel the maintainer's.

- Ghost state machine, stub backend (slice 3, round AE
  2026-12-22): mirrors `ide_host.py` GhostSession in
  `ide.tok` — flag **off by default** (`TOK_IDE_AI=1` or
  `~/.config/tok-ide/ghost.conf` `enabled=1`; strict parse,
  bad config = off + status line, `TOK_IDE_AI=0` kill
  switch), 250 ms debounce on the slice-2 wakeup,
  generation-token stale guard, suppression
  (empty/whitespace/>512/leaked `<fim_*>`), typing the
  ghost head consumes it, any other edit/cursor move/
  selection invalidates. Backend is a fixed stub string
  (`" + 1"`, status line says stub, no model yet; slice 4
  wires the elf). Reversible defaults flagged for the maintainer:
  Tab accepts / Esc dismisses / Ctrl+Right accepts one
  word **only while a ghost is visible** (otherwise the
  keys do exactly what they always did), first-line-only
  render, `C_MUTED` ghost overdrawing text after the
  cursor. `--demo-ghost` screenshot state. Selftest
  158→186 PASS. Flag off by default (stub then).
- Idle redraw loop fixed (round AF 2026-12-22): root
  cause was `draw()`'s `XCopyArea` queueing a NoExpose
  event every frame (GC `graphics_exposures` defaults on)
  and the redraw-on-any-event branch drawing again —
  ~970 redraw/s at idle under Xvfb (4,858 NoExpose in
  5 s, strace; pre-existing, both pre/post slice-2
  binaries). Fix both layers: `XSetGraphicsExposures`
  off at GC creation, plus an `event_marks_redraw`
  whitelist + `need_draw` coalescing flag so unhandled
  events never redraw. After: 3 s idle = 12 startup
  replies, 0 NoExpose, 0 nanosleep, flag off and on.
  On-box idle/typing feel still the maintainer's to judge.
- Loop wakeup (native-wiring slice 2, round AC 2026-12-22):
  `clock_gettime`+`usleep` externs and a monotonic-ms deadline
  the event loop can wake for, ghost feature still absent —
  deadline defaults disarmed, nothing arms it, disarmed loop
  blocks in `XNextEvent` exactly as before. Selftest
  146→158 PASS. Feature absent/off then.

## 0.3.1 — 2026-12-21

- Bright & Cool restyle (2026-12-21): Vibrant Blue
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
  (design), divider above them; examples get the space
  above and scroll (wheel + scrollbar) if they overflow.
  Selftest 144 PASS; Xvfb proof at 900px and 360px heights.
- Examples rail restored to all nine tok-lang examples:
  `structs` back (on-box regression), `errors` and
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

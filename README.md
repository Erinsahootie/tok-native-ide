# Tok IDE (native, written in Tok)

`ide.tok` is a graphical IDE for Tok, written in Tok itself. It
reaches the windowing system through `extern fn` C interop to
Xlib (`libX11`) — no C shim, no Rust, no GUI bindings. Pointers
are `i64`, buffers are `[]u8` slices passed with `addr()`, and
`XEvent` is a byte buffer read at its documented ABI offsets.
The same source compiles with the Python compiler and with the
self-hosted compiler (`tokc.tok`); both builds were verified to
produce a pixel-identical window under Xvfb.

On Wayland it runs through XWayland (`DISPLAY` is set there).
Native Wayland protocol code would need structs and callbacks
Tok does not have yet; that is the honest limit of this version.

## Build and run

Needs: `python3`, `clang`, `ld`, `curl` (only for the AI
panel), and libX11 (`-lX11`; on
Debian/Ubuntu that is the `libx11-dev` package for the linker
symlink — the headers are not needed, Tok declares the
functions itself).

```sh
cd tok-native-ide
./build.sh              # tokc.py compiles ide.tok, links -lX11
./tok-ide               # open the IDE (run from this directory,
                        # or pass the tok-lang dir: ./tok-ide ../tok-lang)
./build.sh --selfhost   # same, but the IDE is compiled by the
                        # self-hosted Tok compiler instead
./tok-ide --selftest    # headless logic checks, no display
./tok-ide --demo        # open, load fib, run it, assemble, exit
./tok-ide --demo-ai     # demo + AI panel open (no-key state)
./tok-ide --demo-ghost  # demo + ghost visible (real elf if found, else labelled stub)
./tok-ide --demo-ghost-multi # labelled multi-line ghost stub
./tok-ide --demo-ghost-push  # labelled push-text-down ghost stub
./tok-ide --screenshot shot.ppm   # demo + PPM screenshot
./tok-ide --ai-test "hi"  # one headless AI request, print reply
```

Run/Asm shell out to `python3 ../tok-lang/tokc.py`
(sibling checkout; `TOK_LANG` env var overrides in build.sh) (found relative to the
working directory, or pass the tok-lang directory as an
argument), write the buffer to `/tmp/tok-ide-run.tok`, and show
the captured output / generated `.s` in the bottom panes.

## What it does

Bright & Cool (the maintainer's palette): Vibrant Blue `#0339F8`, Vibrant
Indigo `#3C40C6`, Violet `#8F00FF`, Turquoise `#40E0D0`, indigo
depth `#4B0082`, muted turquoise `#2EB8A8` over cool greys
`#101014`–`#F4F4F8`, smooth horizontal gradients (interpolated
RGB in ~4px `XFillRectangle` strips — X11 has no gradient fill
here). Top bar is a dark indigo→depth gradient with a turquoise
edge; Run and accent buttons run Vibrant Blue→Violet; the
selected example is calm indigo→deep violet with a turquoise
edge, unselected examples the same gradient darkened; the status
bar is indigo→depth with a turquoise top edge. No menu bar, no
hamburger.

- Editor with Tok syntax highlighting (keywords a readable
  Vibrant Blue tint, types turquoise, strings muted turquoise,
  numbers a violet tint, comments cool grey), line
  numbers, cursor, scrolling.
- The nine examples (`hello fib fizzbuzz primes strings structs errors floats bench`)
  embedded in the left rail; click to load.
- **Run** — compiles the buffer for x86-64 with `tokc.py`,
  links (adding `--link X11` if the source uses `extern fn`),
  runs it, shows stdout/stderr and the exit code.
- **Asm** — assembly pane; the target button toggles
  x86-64/RISC-V and the opt button toggles optimised/`--no-opt`,
  regenerating immediately. (RISC-V is assembly viewing; running
  it still means risky/QEMU outside the IDE.)
- Output pane, token counter in the top bar (same lexer rules
  as `tokc`: comments/whitespace free, strings one token).
- Open/Save `.tok` files: buttons or Ctrl+O/Ctrl+S open a
  centred dialog; type a path (`~/...` means your home
  folder, relative paths are from the folder the IDE was
  started in), Enter or the dialog button confirms, Esc or
  Cancel cancels, Ctrl+A clears. The dialog starts empty
  for an example (so Save never silently writes `hello.tok`)
  and prefilled only with a real opened/saved path. Success
  and failure both name the full path in the status bar.
- Editor basics: selection (anchor+cursor, calm indigo
  highlight) by dragging, double-click word, Shift+arrows/
  Home/End/PgUp/PgDn, Ctrl+A; typing/Backspace/Delete
  replace the selection; Tab/Shift+Tab indents/outdents a
  multi-line selection. Undo/redo is a ring of 512 deltas
  (Ctrl+Z, Ctrl+Y / Ctrl+Shift+Z) with typing, backspace and
  delete runs coalesced into one step; edits bigger than a
  2 KiB delta slot (big paste, AI Replace) chunk into
  several exact deltas. Loading an example/file starts a
  fresh history; the dirty `*` clears when you undo back to
  the saved state.
- Clipboard is real X `CLIPBOARD` selection ownership:
  Ctrl+C/X copy/cut (the IDE owns the selection and serves
  `UTF8_STRING`/`STRING`/`TARGETS` to other apps), Ctrl+V
  pastes asynchronously via `SelectionNotify` (with a
  plain-STRING retry), Shift+Insert / Ctrl+Insert /
  Shift+Delete also work. Every copy/cut/paste reports its
  result or reason in the status bar — no silent nothings.
- F12 go-to-definition (Alt+Left / Shift+F12 back) uses an
  in-IDE index over the current buffer — `fn`/`struct`/
  `enum` definitions, `name :=` fallback — rather than
  shelling out to tokindex, which needs a sibling tok-tools
  checkout and a saved file; the buffer here may be an
  unsaved example. Not-found and already-there both say so.
- Keys: typing, arrows, Home/End, PgUp/PgDn (Ctrl+arrows
  jump words, Ctrl+Home/End file ends), Tab = two spaces,
  Ctrl+R run, Ctrl+I AI panel, Esc closes it / clears the
  selection, Ctrl+Q quit.
  Mouse: click examples, buttons and editor (places the
  cursor, Shift+click extends), drag to select, double-click
  a word; wheel scrolls the pane under the pointer. Window
  is resizable; drawing is double-buffered through an X pixmap.

## AI panel (bring your own key, or local Ollama)

Providers: Anthropic Claude, OpenAI-compatible, Google
Gemini, DeepSeek, or local Ollama.

**AI** button / Ctrl+I opens a right-side panel: **Ask**
(question, packed context — see below — last exchange kept),
**Generate** (describe code, preview, Insert at cursor or
Replace), **Explain** (current file), **Fix error** (code +
last Run output; proposed fix is previewed — Replace to
accept, Dismiss to reject, never a silent overwrite), and
**Explain asm**. Ask/Generate use the same modal dialog as
Open/Save. The reply pane word-wraps and wheel-scrolls. With
no provider configured the panel just explains setup and the
IDE works fully without it.

Pick a provider with environment variables (set before
launching), or the same settings in
`~/.config/tok-ide/ai.conf` (`provider=`, `key=`, `model=`,
`url=` lines; env vars win over the file):

```sh
# Anthropic Claude (your key)
TOK_AI_PROVIDER=anthropic TOK_AI_KEY=sk-ant-... ./tok-ide
# OpenAI-compatible (your key; TOK_AI_URL for other endpoints)
TOK_AI_PROVIDER=openai TOK_AI_KEY=sk-... ./tok-ide
# Google Gemini (your key from Google AI Studio,
# https://aistudio.google.com/apikey; GEMINI_API_KEY also works
# as the key if TOK_AI_KEY is unset)
TOK_AI_PROVIDER=gemini TOK_AI_KEY=AIza... ./tok-ide
# DeepSeek (your key; OpenAI-compatible; DEEPSEEK_API_KEY also
# works as the key if TOK_AI_KEY is unset)
TOK_AI_PROVIDER=deepseek TOK_AI_KEY=sk-... ./tok-ide
# Local Ollama (no key; needs `ollama serve` + a pulled model)
TOK_AI_PROVIDER=ollama TOK_AI_MODEL=llama3.1 ./tok-ide
```

`TOK_AI_MODEL` overrides the model (defaults
`claude-3-5-sonnet-latest`, `gpt-4o-mini`,
`gemini-2.5-flash`, `deepseek-flash`, `llama3.1`).

Model presets — set provider + `TOK_AI_MODEL` (or `provider=` /
`model=` in `ai.conf`). Standard API model IDs; the model stays
editable, and if your key cannot use one the provider rejects it
and you pick another model:

| Preset | `TOK_AI_PROVIDER` | `TOK_AI_MODEL` |
|---|---|---|
| Claude Opus 5.5 | `anthropic` | `claude-opus-5-5` |
| GPT-6.2 Sol | `openai` | `gpt-6.2-sol` |
| Claude Fable 5.2 | `anthropic` | `claude-fable-5-2` |
| Gemini 4 Neon | `gemini` | `gemini-4-neon` |
| DeepSeek V4.1 Flash | `deepseek` | `deepseek-flash` |

The same list is in the panel's setup text.
`TOK_AI_URL` overrides the full endpoint URL (for Gemini the
default is built from the model:
`https://generativelanguage.googleapis.com/v1beta/models/<model>:generateContent`,
key in the `x-goog-api-key` header, never in the URL). Never commit a
key — config lives outside the repo, and the key is sent only
as a header, never in the request body.

Packed context (Ask/Generate): a tokpack-style pack built
in-IDE over the current buffer, for the same reason F12
does not shell out to tokindex (sibling checkout + saved
file assumed; the buffer may be unsaved). Files up to
16 KiB go whole. Larger files send a definitions index
(every top-level signature) plus the relevant bodies: the
definition containing the cursor, definitions named in the
question, and definitions the containing one calls (one
hop), plus any selected text — labelled as packed, with
omitted bodies listed by signature. Explain and Fix error
still send the whole file (Fix must return a complete
corrected file).

How it works, plainly: the IDE builds the JSON request in Tok
(system prompt condensed from `tok-lang/book/Tok-for-AI.md`),
writes it to `/tmp/tok-ide-ai-req.json`, and runs `curl`
(60s cap) with a curl config file created mode 600 holding
the URL and key header, deleted right after the call — so the
key is not in the process list. The reply JSON is parsed in
Tok (Anthropic / OpenAI / Gemini / DeepSeek / Ollama shapes, error messages,
`\uXXXX` escapes). **The call blocks the IDE** while it waits
("asking AI..." is drawn first); Tok has no threads yet.
Privacy: your code/question go to the provider you chose —
with Ollama nothing leaves the machine. Context sent is
capped (~40 KB of file/assembly, 16 KB of Run output).
`./tok-ide --ai-test "prompt"` does one request headless,
which is also how the transport is mock-tested without a key.

## Ghost autocomplete (slice 4 + AI/AJ/AK, real model, flag off)

Off by default; the editor is identical to before until
you turn it on with `TOK_IDE_AI=1` or
`~/.config/tok-ide/ghost.conf` (`enabled=1`, optional
`debounce_ms=` / `min_prefix_chars=` / `elf_path=` /
`pack_path=` / `timeout_ms=` / `profile=` / `format=` /
`cache_lam=` / `push=`; unknown keys or bad values keep it off and
say so in the status bar; `TOK_IDE_AI=0` overrides a
saved enable). The backend is the Q2 model elf
(`tok_ai_mini_q2.elf --greedy-fim`, cap16, no_repeat 4)
run as a background subprocess — the editor never blocks
on it, a result that arrives after you have typed on is
discarded, and one that takes over `timeout_ms`
(default 2000) is dropped with a status line. It looks
for the elf/pack beside the IDE, in a sibling
`../tok-ai-model/` checkout, or where `TOK_IDE_AI_ELF` /
`TOK_IDE_AI_PACK` (or the conf keys) point; an explicit
path that is missing means unavailable, never a silent
switch to a different model, and the status bar names
the live pack **and profile**.

Format/profile (round AJ): the default is unchanged —
**PSM + cache 0**, the measured host defaults. The
round-Q **L2R + cache lam=0.08** profile is explicit
opt-in only: `profile=l2r-cache` in ghost.conf or
`TOK_IDE_AI_PROFILE=l2r-cache` (`profile=psm` is the
default). `format=psm|spm|l2r` and `cache_lam=0..1`
(≤3 decimals) override individually, later keys win,
and `TOK_IDE_AI_FORMAT` / `TOK_IDE_AI_CACHE_LAM` do the
same from the environment; a bad profile/format/lam
keeps the ghost off and names itself, never a guessed
profile. Flipping the default to L2R (or SPM) is still
the maintainer's call — this only makes the measured candidate
one config line away, with the status bar always
showing which profile is live
(e.g. `ghost on: weights_medium_cycle6.int8.bin
L2R+cache0.08 cap16`).

While a ghost is visible: Tab accepts it, Esc dismisses
it (no re-arm), Ctrl+Right accepts one word, typing its
first character consumes it. With no ghost visible those
keys do exactly what they always did (Tab indents, Esc
closes the panel/clears selection, Ctrl+Right jumps a
word), and a selection means no ghost at all. Up to
**6 ghost lines render** (round AI), in muted grey:
line 1 at the cursor, later lines at the editor margin
with their own indent, clipped to the pane and to the
rows below the cursor, `...` when lines are cut, an
editor-bg fill behind the ghost text only so overdrawn
real text does not show through mid-word. Those
bindings and the render are reversible defaults
awaiting the maintainer's call, not settled design.

Push-text-down (round AK, prototype, **off by default**):
`push=1` in ghost.conf or `TOK_IDE_AI_PUSH=1` makes ghost
lines 2+ occupy virtual rows — real lines below the
cursor (and their line numbers) shift down instead of
being overdrawn, clip at the pane bottom, and shift back
on accept/dismiss; clicks in the virtual rows land on
the cursor line, clicks below map back up. Cursor,
selection, scroll and accept are unchanged; suffix text
after the cursor on the cursor line still sits under
ghost line 1. Status bar appends `push` when it is on.
`--demo-ghost-push` is the labelled stub screenshot
(`ghost-push.png`); overdraw vs push is the maintainer's feel call.
`./tok-ide --demo-ghost --screenshot ghost.ppm` shows a
real ghost headlessly, `--demo-ghost-multi` a labelled
deterministic multi-line stub, and
`TOK_IDE_AI=1 ./tok-ide --ghost-test "s := 41"` prints
one real suggestion without a display (add
`TOK_IDE_AI_PROFILE=l2r-cache` for the opt-in profile).

## Limits (v1, stated plainly)

- X11/XWayland only; assumes a 24-bit TrueColor visual (pixel
  values are `0xRRGGBB` directly) and the X `fixed` font
  (falls back to the GC default font if `fixed` is missing).
- ASCII typing only; no find/replace yet. One buffer, no
  tabs. Clipboard is text-only `CLIPBOARD` (no PRIMARY /
  middle-click selection, no images); if another app takes
  the clipboard, the IDE's copy is gone with it, as X
  selections work. Undo history is 512 deltas; indenting a
  selection is one delta per line.
- Buffer caps: editor 256 KiB, output 64 KiB, assembly 1 MiB
  (truncated for display, never for compilation).
- AI: one blocking curl call at a time (60s cap, IDE frozen
  meanwhile), no streaming, single-turn plus the last Ask
  exchange as context, reply parsing is a small hand-rolled
  JSON extractor (not a general parser), generated code is
  only previewed/inserted — it is not auto-compiled or run.
- Run always targets native x86-64 and uses fixed `/tmp` file
  names, so two IDE instances running programs at once would
  collide. Programs that read stdin will see EOF.
- Memory: redraw allocates nothing (preallocated scratch
  buffers) and file reads are arena mark/reset, so the IDE
  survives indefinite use. (First version allocated per
  redraw into Tok's bump arena and eventually trapped
  `arena exhausted` on a real desktop; fixed, with a
  selftest regression check. Redraws also coalesce queued
  events, so an Expose storm cannot spin the loop. Round
  AF: `XCopyArea` no longer queues a NoExpose per frame
  (`XSetGraphicsExposures` off) and only screen-changing
  events mark a redraw — idle is a blocking `XNextEvent`,
  measured 0 NoExpose / 0 sleeps in 3 s under Xvfb.)
- Highlighting is lexical (one scanner shared with the token
  counter), not a parse — same honesty level as most editors.

## On-box checklist (the reference machine, Wayland)

The sandbox proof is Xvfb (see the stage report); a real
Wayland/XWayland session still needs eyes on it:

```sh
cd tok-native-ide   # sibling of tok-lang/
./build.sh --selfhost
./tok-ide --selftest        # expect: 216 PASS, selftest: all passed
./tok-ide                   # window opens, Bright & Cool
```

Then verify: drag-select some code (calm indigo highlight,
status shows `sel N`), Ctrl+C and paste into another app,
copy text in another app and Ctrl+V it in, Ctrl+Z/Ctrl+Y
undo/redo a typed run and a paste, double-click a word,
Shift+arrows + type to replace, F12 on a `fib(...)` call
jumps to its definition and Alt+Left returns; Ctrl+I opens the AI panel (setup text with no
key; with `TOK_AI_PROVIDER=ollama` and Ollama running, Ask a
question and Generate something, Insert it, Run it); type in
the editor (cursor, highlighting update);
click each example; **Run** fib and primes (output + exit 0);
toggle RISC-V and no-opt (assembly pane changes); resize the
window (panes follow, no smearing); click Save (dialog appears centre-screen), save to
`~/tok-test.tok`, edit, Ctrl+O reopen it; close via the window's close button
(WM_DELETE_WINDOW) and via Ctrl+Q. If the window does not open,
check `echo $DISPLAY` — XWayland must be providing it.

MIT licence — see [LICENSE](LICENSE).

## Version

Current version: **0.8.0** — family-wide semantic versioning by
stage/round (patch = small bugfixes, minor = bigger features,
major =
breaking), recorded in `VERSION`; see `CHANGELOG.md` and the
family changelog in tok-lang.

## Licence

GPL-3.0-or-later (see LICENSE). Dependencies keep their own licences.

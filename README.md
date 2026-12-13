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

Needs: `python3`, `clang`, `ld`, and libX11 (`-lX11`; on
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
./tok-ide --screenshot shot.ppm   # demo + PPM screenshot
```

Run/Asm shell out to `python3 ../tok-lang/tokc.py`
(sibling checkout; `TOK_LANG` env var overrides in build.sh) (found relative to the
working directory, or pass the tok-lang directory as an
argument), write the buffer to `/tmp/tok-ide-run.tok`, and show
the captured output / generated `.s` in the bottom panes.

## What it does

Pluto colours exactly (`#2E2E2E` base, `#434343` hover/selected,
`#3E88FF` accent, `#A1C0EB` secondary, white text; muted grey
only for comments and line numbers). No menu bar, no hamburger.

- Editor with Tok syntax highlighting (keywords/builtins accent,
  types/strings/numbers secondary, comments muted), line
  numbers, cursor, scrolling.
- The six examples (`hello fib fizzbuzz primes strings bench`)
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
- Keys: typing, arrows, Home/End, PgUp/PgDn, Tab = two spaces,
  Ctrl+R run, Ctrl+Q quit. Mouse: click examples, buttons and
  editor (places the cursor); wheel scrolls the pane under the
  pointer. Window is resizable; drawing is double-buffered
  through an X pixmap.

## Limits (v1, stated plainly)

- X11/XWayland only; assumes a 24-bit TrueColor visual (pixel
  values are `0xRRGGBB` directly) and the X `fixed` font
  (falls back to the GC default font if `fixed` is missing).
- ASCII typing only; no text selection, clipboard, undo, or
  find/replace. One buffer, no tabs.
- Buffer caps: editor 256 KiB, output 64 KiB, assembly 1 MiB
  (truncated for display, never for compilation).
- Run always targets native x86-64 and uses fixed `/tmp` file
  names, so two IDE instances running programs at once would
  collide. Programs that read stdin will see EOF.
- Memory: redraw allocates nothing (preallocated scratch
  buffers) and file reads are arena mark/reset, so the IDE
  survives indefinite use. (First version allocated per
  redraw into Tok's bump arena and eventually trapped
  `arena exhausted` on a real desktop; fixed, with a
  selftest regression check. Redraws also coalesce queued
  events, so an Expose storm cannot spin the loop.)
- Highlighting is lexical (one scanner shared with the token
  counter), not a parse — same honesty level as most editors.

## On-box checklist (Joel's box, Wayland)

The sandbox proof is Xvfb (see the stage report); a real
Wayland/XWayland session still needs eyes on it:

```sh
cd tok-native-ide   # sibling of tok-lang/
./build.sh --selfhost
./tok-ide --selftest        # expect: selftest: all passed
./tok-ide                   # window opens, Pluto colours
```

Then verify: type in the editor (cursor, highlighting update);
click each example; **Run** fib and primes (output + exit 0);
toggle RISC-V and no-opt (assembly pane changes); resize the
window (panes follow, no smearing); click Save (dialog appears centre-screen), save to
`~/tok-test.tok`, edit, Ctrl+O reopen it; close via the window's close button
(WM_DELETE_WINDOW) and via Ctrl+Q. If the window does not open,
check `echo $DISPLAY` — XWayland must be providing it.

MIT licence — see [LICENSE](LICENSE).

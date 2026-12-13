#!/bin/sh
# Build the native Tok IDE (ide.tok, written in Tok) via extern fn
# to Xlib. Default: Python compiler. --selfhost: build the Tok
# compiler from tokc.tok first, then compile the IDE with it
# (assembly-only, so clang does the assemble+link step).
set -eu
cd "$(dirname "$0")"
ROOT=${TOK_LANG:-../tok-lang}
OUT=tok-ide
if [ "${1:-}" = "--selfhost" ]; then
    echo "stage 0: tokc.py compiles tokc.tok"
    python3 "$ROOT/tokc.py" "$ROOT/tokc.tok" --target x86_64 \
        --elf -o /tmp/tokc-stage0.elf
    echo "stage 1: self-hosted compiler compiles tokc.tok"
    /tmp/tokc-stage0.elf "$ROOT/tokc.tok" --target x86_64 \
        -o /tmp/tokc-stage1.s
    clang -c /tmp/tokc-stage1.s -o /tmp/tokc-stage1.o
    ld -o /tmp/tokc-stage1.elf /tmp/tokc-stage1.o
    echo "IDE: self-hosted compiler compiles ide.tok"
    /tmp/tokc-stage1.elf ide.tok --target x86_64 -o /tmp/tok-ide.s
    clang -c /tmp/tok-ide.s -o /tmp/tok-ide.o
    clang /tmp/tok-ide.o -lX11 -o "$OUT"
else
    python3 "$ROOT/tokc.py" ide.tok --target x86_64 --elf \
        --link X11 -o /tmp/tok-ide-py.elf
    cp /tmp/tok-ide-py.elf "$OUT"
fi
echo "built ./$OUT"
echo "run:   ./$OUT            (needs DISPLAY; XWayland counts)"
echo "check: ./$OUT --selftest (no display needed)"

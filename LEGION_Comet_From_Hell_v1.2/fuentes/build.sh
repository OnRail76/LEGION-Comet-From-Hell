#!/bin/sh
# uso: DASM=/ruta/dasm ./build.sh
cd "$(dirname "$0")"
[ -z "$DASM" ] && [ -d ../ext/dasm ] && DASM=$(pwd)/../ext/dasm
D=${DASM:?indica la carpeta de dasm: DASM=/ruta/dasm}
python3 tools/gen_gfx.py && python3 tools/gen_text.py && \
$D/bin/dasm legion.asm -I. -I$D/machines/atari2600 -f3 -oLEGION.bin -slegion.sym -llegion.lst

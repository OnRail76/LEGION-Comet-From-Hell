#!/bin/sh
# ROM de medida: guarda en dbg1/dbg2 el tiempo libre de VBLANK y overscan
[ -z "$DASM" ] && [ -d ../ext/dasm ] && DASM=$(pwd)/../ext/dasm
D=${DASM:?indica la carpeta de dasm: DASM=/ruta/dasm}
$D/bin/dasm legion.asm -I. -I$D/machines/atari2600 -f3 -DDEBUG=1 -o/tmp/dbg.bin -s/tmp/dbg.sym >/dev/null

#!/bin/bash
# makes vision.b64 (base64 machine code, 64-bit) from vision.c with mingw-w64. All constants are placed inside the code, so it runs at any address
set -e; cd "$(dirname "$0")"
x86_64-w64-mingw32-gcc -O3 -msse2 -mno-stack-arg-probe -ffast-math -ffreestanding -fno-asynchronous-unwind-tables -fno-ident -fno-tree-loop-distribute-patterns -fno-stack-protector -c vision.c -o v.o
x86_64-w64-mingw32-ld --image-base 0 -T flat.ld -e vision v.o -o v.pe
x86_64-w64-mingw32-objcopy -O binary -j .text v.pe v.bin
echo "outside: $(x86_64-w64-mingw32-nm -u v.o)"; base64 -w0 v.bin > vision.b64; wc -c v.bin vision.b64; rm v.o v.pe

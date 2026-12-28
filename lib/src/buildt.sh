#!/bin/bash
# makes t86.txt and x64.txt (base64 machine code) from text.c, or from bloom.c with "buildt.sh bloom", with mingw-w64
F="-O2 -fno-tree-vectorize -fno-tree-slp-vectorize -msse2 -ffreestanding -fno-asynchronous-unwind-tables -fno-ident -fno-tree-loop-distribute-patterns -fno-stack-protector -fno-toplevel-reorder"
i686-w64-mingw32-gcc $F -mstackrealign -fno-pic -c ${1:-text}.c -o t86.o
x86_64-w64-mingw32-gcc $F -c ${1:-text}.c -o t64.o
for a in i686:t86 x86_64:t64; do o=${a#*:}; ${a%:*}-w64-mingw32-objdump -r $o.o | grep -A3 "RELOCATION" ; ${a%:*}-w64-mingw32-objdump -h $o.o | grep -E "text|data|bss"; ${a%:*}-w64-mingw32-objdump -d $o.o | grep ">:" ; ${a%:*}-w64-mingw32-objcopy -O binary -j .text $o.o $o.bin; base64 -w0 $o.bin > $o.txt; wc -c $o.bin; done

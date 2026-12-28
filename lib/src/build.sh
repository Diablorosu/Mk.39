#!/bin/bash
# makes x86.txt and x64.txt (base64 machine code) from search.c with mingw-w64
F="-O2 -msse2 -ffreestanding -fno-asynchronous-unwind-tables -fno-ident -fno-tree-loop-distribute-patterns -fno-stack-protector -fno-toplevel-reorder"
i686-w64-mingw32-gcc $F -mstackrealign -fno-pic -c search.c -o x86.o
x86_64-w64-mingw32-gcc $F -c search.c -o x64.o
for a in i686:x86 x86_64:x64; do o=${a#*:}; ${a%:*}-w64-mingw32-objdump -r $o.o | grep -A3 "RELOCATION" ; ${a%:*}-w64-mingw32-objdump -h $o.o | grep -E "text|data|bss"; ${a%:*}-w64-mingw32-objdump -d $o.o | grep ">:" ; ${a%:*}-w64-mingw32-objcopy -O binary -j .text $o.o $o.bin; base64 -w0 $o.bin > $o.txt; wc -c $o.bin; done

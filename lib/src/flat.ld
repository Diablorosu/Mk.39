SECTIONS { . = 0x1000; .text : { *(.text.start) *(.text*) *(.rdata*) *(.rodata*) *(.data*) } /DISCARD/ : { *(.pdata*) *(.xdata*) *(.comment*) *(.eh_frame*) *(.reloc*) *(.idata*) } }

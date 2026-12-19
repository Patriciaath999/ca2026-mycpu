#!/usr/bin/env python3
"""Copy strings.elf (SimCtrl console) and point its platform_putchar at the UART's
TXDATA without any read of STATUS: lui a5,0x10001 -> lui a5,0x10000 and
sw a0,4(a5) -> sw a0,0(a5). Same 4 instructions, same layout."""
import struct, sys
src, dst, func = sys.argv[1], sys.argv[2], int(sys.argv[3], 16)
d = bytearray(open(src, 'rb').read())
phoff = struct.unpack_from('<I', d, 0x1c)[0]
phentsize, phnum = struct.unpack_from('<HH', d, 0x2a)
def off(addr):
    for i in range(phnum):
        t, o, v, p, fs, ms = struct.unpack_from('<IIIIII', d, phoff + i * phentsize)
        if t == 1 and p <= addr < p + fs:
            return o + addr - p
    raise SystemExit('address not in a loaded segment')
want = {func: (0x100017b7, 0x100007b7), func + 8: (0x00a7a223, 0x00a7a023)}
for a, (old, new) in want.items():
    o = off(a); cur = struct.unpack_from('<I', d, o)[0]
    assert cur == old, f'{a:x}: found {cur:08x}, expected {old:08x}'
    struct.pack_into('<I', d, o, new)
open(dst, 'wb').write(d)
print('patched', dst)

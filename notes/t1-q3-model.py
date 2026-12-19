#!/usr/bin/env python3
"""Q3 prediction: the Q1 ISS (CPI = 1) with SimCtrl's CYCLE and INSTRET counters.
On a core that retires one instruction every cycle both counters advance together,
so the model returns the instruction count for both; a constant offset between
them cancels in every difference the program takes.
Usage: q3model.py <q1model.py> <elf>"""
import sys
src = open(sys.argv[1]).read()
src = src.replace(
    "            if a == 0x10000008:\n                return 1 if uart.tx_ready() else 0\n            return 0",
    "            if a == 0x10000008:\n                return 1 if uart.tx_ready() else 0\n"
    "            if a in (0x10001008, 0x10001010):\n                READS.append((a, cycle, pc))\n                return cycle & 0xffffffff\n"
    "            return 0")
src = src.replace("if __name__ == '__main__':", "if False:")
READS = []
g = {'READS': READS, '__name__': 'q3'}
exec(compile(src, 'q1model', 'exec'), g)
cyc, out, polls, code = g['run'](sys.argv[2], 0)
sys.stdout.write(bytes(out).decode())
print(f'[model] total cycles=instret={cyc} exit={code}')
for a, c, pc in READS:
    print(f'[model] read {"CYCLE_LO  " if a == 0x10001008 else "INSTRET_LO"} at record {c + 1} pc={pc:08x}')
